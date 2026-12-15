//! Settings and modules (WP settings-platform): the engine's typed settings as JSON text,
//! the modules with their hosts, turning a module on and off and clearing its data.
//!
//! A setting value crosses as JSON text (`"\"dark\""`, `"true"`, `"70"`); the engine
//! checks it against its kind, so Dart cannot store a value the desktop app would refuse.

use sandchart_core::module::{Role, Scheme, Switch};
use sandchart_engine::ModuleInfo;
use serde_json::Value;
use tokio::sync::broadcast::error::RecvError;

use crate::api::dto::BridgeError;
use crate::api::engine::SandchartEngine;
use crate::frb_generated::StreamSink;
use crate::runtime::runtime;

/// One setting: its key (`appearance.theme`) and its value as JSON text.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SettingDto {
    pub key: String,
    pub value_json: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ModuleSwitchDto {
    /// Always on; the user cannot turn it off.
    Fixed,
    /// On until turned off.
    DefaultOn,
    /// Off until turned on.
    OptIn,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum HostRoleDto {
    /// Whenever the module is on.
    Primary,
    /// Only when the primary host does not work.
    Fallback,
    /// Only when the user asks for something.
    OnDemand,
}

/// A host a module contacts. `purpose` is a stable id such as `market_data`, which the
/// app translates.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct HostDto {
    pub scheme: String,
    pub name: String,
    pub port: u16,
    pub role: HostRoleDto,
    pub purpose: String,
}

/// A module and its state, for the modules screen.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ModuleDto {
    pub id: String,
    pub switch_kind: ModuleSwitchDto,
    pub enabled: bool,
    /// Cached candles of the module's sources.
    pub candles: u64,
    pub hosts: Vec<HostDto>,
    pub sources: Vec<String>,
}

fn setting(key: &str, value: &Value) -> SettingDto {
    SettingDto {
        key: key.to_owned(),
        value_json: value.to_string(),
    }
}

fn scheme(s: Scheme) -> String {
    s.as_str().to_owned()
}

impl From<ModuleInfo> for ModuleDto {
    fn from(m: ModuleInfo) -> Self {
        Self {
            id: m.def.id.to_owned(),
            switch_kind: match m.def.switch {
                Switch::Fixed => ModuleSwitchDto::Fixed,
                Switch::DefaultOn => ModuleSwitchDto::DefaultOn,
                Switch::OptIn => ModuleSwitchDto::OptIn,
            },
            enabled: m.enabled,
            candles: m.candles,
            hosts: m
                .def
                .hosts
                .iter()
                .map(|h| HostDto {
                    scheme: scheme(h.scheme),
                    name: h.name.to_owned(),
                    port: h.port,
                    role: match h.role {
                        Role::Primary => HostRoleDto::Primary,
                        Role::Fallback => HostRoleDto::Fallback,
                        Role::OnDemand => HostRoleDto::OnDemand,
                    },
                    purpose: h.purpose.to_owned(),
                })
                .collect(),
            sources: m.def.sources.iter().map(|s| (*s).to_owned()).collect(),
        }
    }
}

impl SandchartEngine {
    /// Every setting the user can see, defaults filled in, in the engine's order.
    pub fn settings(&self) -> Result<Vec<SettingDto>, BridgeError> {
        let s = runtime().block_on(self.core().settings())?;
        Ok(s.values.iter().map(|(k, v)| setting(k, v)).collect())
    }

    /// Stores one setting. `value_json` must be JSON that fits the key's kind; an unknown
    /// key, a value that does not fit and a reserved key are refused as invalid input.
    pub fn set_setting(&self, key: String, value_json: String) -> Result<(), BridgeError> {
        let value: Value = serde_json::from_str(&value_json)
            .map_err(|e| BridgeError::invalid(format!("{key}: not JSON: {e}")))?;
        runtime().block_on(self.core().set_setting(&key, value))?;
        Ok(())
    }

    /// The settings that change, as they are written (by this app or another reader of
    /// the database). When the reader falls behind it gets every setting again.
    pub fn watch_settings(&self, sink: StreamSink<Vec<SettingDto>>) {
        let mut rx = self.core().settings_events();
        let engine = std::sync::Arc::clone(self.core());
        runtime().spawn(async move {
            loop {
                let batch = match rx.recv().await {
                    Ok(changed) => changed.0.iter().map(|(k, v)| setting(k, v)).collect(),
                    Err(RecvError::Lagged(_)) => match engine.settings().await {
                        Ok(s) => s.values.iter().map(|(k, v)| setting(k, v)).collect(),
                        Err(_) => continue,
                    },
                    Err(RecvError::Closed) => break,
                };
                if sink.add(batch).is_err() {
                    break; // the Dart stream was cancelled
                }
            }
        });
    }

    /// Every module in the registry's order, with its hosts and cached candle count.
    pub fn modules(&self) -> Result<Vec<ModuleDto>, BridgeError> {
        let modules = runtime().block_on(self.core().modules())?;
        Ok(modules.into_iter().map(ModuleDto::from).collect())
    }

    /// Turns module `id` on or off at once. A module with a fixed switch is refused.
    pub fn set_module_enabled(&self, id: String, enabled: bool) -> Result<(), BridgeError> {
        runtime().block_on(self.core().set_module_enabled(&id, enabled))?;
        Ok(())
    }

    /// Deletes the cached candles of module `id`, which must be off; returns how many went.
    pub fn clear_module_data(&self, id: String) -> Result<u64, BridgeError> {
        Ok(runtime().block_on(self.core().clear_module_data(&id))?)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::api::dto::BridgeErrorKind;

    fn open_temp() -> (tempfile::TempDir, SandchartEngine) {
        let dir = tempfile::tempdir().unwrap();
        let engine = SandchartEngine::open(dir.path().display().to_string(), None).unwrap();
        (dir, engine)
    }

    fn value_of(engine: &SandchartEngine, key: &str) -> String {
        engine
            .settings()
            .unwrap()
            .into_iter()
            .find(|s| s.key == key)
            .unwrap_or_else(|| panic!("no setting {key}"))
            .value_json
    }

    #[test]
    fn defaults_come_as_json_text() {
        let (_dir, engine) = open_temp();
        assert_eq!(value_of(&engine, "appearance.theme"), "\"dark\"");
        assert_eq!(value_of(&engine, "appearance.candles"), "\"mono\"");
        assert_eq!(value_of(&engine, "appearance.language"), "\"auto\"");
        assert_eq!(value_of(&engine, "alerts.volume"), "70");
    }

    #[test]
    fn reserved_meta_keys_are_not_listed() {
        let (_dir, engine) = open_temp();
        assert!(
            engine
                .settings()
                .unwrap()
                .iter()
                .all(|s| !s.key.starts_with("meta."))
        );
    }

    #[test]
    fn a_written_setting_reads_back() {
        let (_dir, engine) = open_temp();
        engine
            .set_setting("appearance.theme".into(), "\"light\"".into())
            .unwrap();
        assert_eq!(value_of(&engine, "appearance.theme"), "\"light\"");
    }

    #[test]
    fn bad_values_are_invalid_input() {
        let (_dir, engine) = open_temp();
        for (key, value) in [
            ("appearance.theme", "\"pink\""), // not one of the enum
            ("appearance.theme", "not json"), // not JSON at all
            ("alerts.volume", "101"),         // out of range
            ("no.such.key", "true"),          // unknown key
            ("meta.legacyImported", "true"),  // reserved
        ] {
            let err = engine.set_setting(key.into(), value.into()).unwrap_err();
            assert_eq!(err.kind, BridgeErrorKind::InvalidInput, "{key} = {value}");
        }
        assert_eq!(value_of(&engine, "appearance.theme"), "\"dark\"");
    }

    #[test]
    fn modules_list_binance_on_and_updates_fixed() {
        let (_dir, engine) = open_temp();
        let modules = engine.modules().unwrap();
        let binance = modules.iter().find(|m| m.id == "binance").unwrap();
        assert_eq!(binance.switch_kind, ModuleSwitchDto::DefaultOn);
        assert!(binance.enabled);
        assert_eq!(binance.candles, 0);
        assert_eq!(binance.sources, vec!["binance".to_owned()]);
        assert!(binance.hosts.iter().any(|h| h.purpose == "live_candles"));
        let updates = modules.iter().find(|m| m.id == "updates").unwrap();
        assert_eq!(updates.switch_kind, ModuleSwitchDto::Fixed);
        assert!(updates.enabled);
        assert!(
            updates
                .hosts
                .iter()
                .any(|h| h.name == "github.com" && h.port == 443 && h.scheme == "https")
        );
    }

    #[test]
    fn a_module_turns_off_and_its_data_clears() {
        let (_dir, engine) = open_temp();
        // Clearing an enabled module is refused: a live stream could write meanwhile.
        let err = engine.clear_module_data("binance".into()).unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);

        engine.set_module_enabled("binance".into(), false).unwrap();
        let binance = engine
            .modules()
            .unwrap()
            .into_iter()
            .find(|m| m.id == "binance");
        assert!(!binance.unwrap().enabled);
        assert!(
            !engine
                .allowed_hosts()
                .unwrap()
                .iter()
                .any(|h| h.contains("binance"))
        );
        assert_eq!(engine.clear_module_data("binance".into()).unwrap(), 0);

        engine.set_module_enabled("binance".into(), true).unwrap();
        assert!(
            engine
                .allowed_hosts()
                .unwrap()
                .iter()
                .any(|h| h.contains("binance"))
        );
    }

    #[test]
    fn a_fixed_module_cannot_be_turned_off() {
        let (_dir, engine) = open_temp();
        let err = engine
            .set_module_enabled("updates".into(), false)
            .unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
        let err = engine.set_module_enabled("nope".into(), true).unwrap_err();
        assert_eq!(err.kind, BridgeErrorKind::InvalidInput);
    }

    #[test]
    fn watch_settings_sends_each_write() {
        let (_dir, engine) = open_temp();
        let mut rx = engine.core().settings_events();
        engine
            .set_setting("appearance.candles".into(), "\"safe\"".into())
            .unwrap();
        let changed = runtime().block_on(rx.recv()).unwrap();
        let batch: Vec<SettingDto> = changed.0.iter().map(|(k, v)| setting(k, v)).collect();
        assert_eq!(
            batch,
            vec![SettingDto {
                key: "appearance.candles".into(),
                value_json: "\"safe\"".into()
            }]
        );
    }
}
