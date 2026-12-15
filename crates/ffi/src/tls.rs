//! Trusted root certificates for the core's HTTPS and WSS clients.
//!
//! The core uses rustls with `rustls-native-certs`, which finds the system roots through
//! OpenSSL's file locations. Android keeps them elsewhere, so without help every request
//! fails with "error sending request". `rustls-native-certs` also reads `SSL_CERT_DIR`;
//! point it at Android's store before the first client is built.

/// Android's system CA directories: the updatable Conscrypt APEX (Android 14+) first,
/// then the classic system store. Missing ones are skipped by the reader.
#[cfg_attr(not(target_os = "android"), allow(dead_code))]
pub(crate) const ANDROID_CA_DIRS: &str =
    "/apex/com.android.conscrypt/cacerts:/system/etc/security/cacerts";

/// Sets `SSL_CERT_DIR` on Android unless the process already has one. No-op elsewhere.
pub(crate) fn use_system_roots() {
    #[cfg(target_os = "android")]
    if std::env::var_os("SSL_CERT_DIR").is_none() {
        // SAFETY: called once from `SandchartEngine::open` before the engine starts any
        // thread that reads the environment.
        unsafe { std::env::set_var("SSL_CERT_DIR", ANDROID_CA_DIRS) };
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn android_dirs_are_absolute_and_colon_separated() {
        let dirs: Vec<&str> = ANDROID_CA_DIRS.split(':').collect();
        assert_eq!(dirs.len(), 2);
        assert!(
            dirs.iter()
                .all(|d| d.starts_with('/') && d.ends_with("cacerts"))
        );
    }
}
