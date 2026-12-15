//! Calls that need no engine.

/// Called once by the generated `RustLib.init()`.
#[flutter_rust_bridge::frb(init)]
pub fn init_app() {
    flutter_rust_bridge::setup_default_user_utils();
}

/// The version of this bridge crate, shown in Settings → About.
#[flutter_rust_bridge::frb(sync)]
pub fn bridge_version() -> String {
    env!("CARGO_PKG_VERSION").to_string()
}

/// The upstream Sandchart commit the core is built from.
#[flutter_rust_bridge::frb(sync)]
pub fn core_revision() -> String {
    crate::api::dto::CORE_REVISION.to_string()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn versions_are_not_empty() {
        assert!(!bridge_version().is_empty());
        assert_eq!(core_revision().len(), 40);
    }
}
