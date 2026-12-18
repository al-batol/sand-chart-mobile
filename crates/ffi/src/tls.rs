//! Trusted root certificates for the core's HTTPS and WSS clients.
//!
//! The core uses rustls with `rustls-native-certs`, which finds the system roots through
//! OpenSSL's file locations on every Unix except macOS. Neither Android nor iOS keeps
//! them there, so without help every request fails with "error sending request".
//! `rustls-native-certs` also reads `SSL_CERT_DIR` and `SSL_CERT_FILE`; set one of them
//! before the first client is built.
//!
//! - Android: point `SSL_CERT_DIR` at the system store.
//! - iOS: apps cannot read the system trust store as files, so write the Mozilla root
//!   set (`webpki-root-certs`) as a PEM file next to the database and point
//!   `SSL_CERT_FILE` at it.

use std::path::Path;

/// Android's system CA directories: the updatable Conscrypt APEX (Android 14+) first,
/// then the classic system store. Missing ones are skipped by the reader.
#[cfg_attr(not(target_os = "android"), allow(dead_code))]
pub(crate) const ANDROID_CA_DIRS: &str =
    "/apex/com.android.conscrypt/cacerts:/system/etc/security/cacerts";

/// File name of the iOS root bundle inside the data directory.
#[cfg_attr(not(target_os = "ios"), allow(dead_code))]
pub(crate) const IOS_BUNDLE_NAME: &str = "tls-roots.pem";

/// Makes the platform's (or a bundled) root store visible to `rustls-native-certs`,
/// unless the process already sets one. Call once, before the engine starts threads.
pub(crate) fn use_system_roots(data_dir: &Path) {
    let preset =
        std::env::var_os("SSL_CERT_DIR").is_some() || std::env::var_os("SSL_CERT_FILE").is_some();
    if !preset {
        set_platform_roots(data_dir);
    }
}

#[cfg(target_os = "android")]
fn set_platform_roots(_data_dir: &Path) {
    // SAFETY: called once from `SandchartEngine::open` before the engine starts any
    // thread that reads the environment.
    unsafe { std::env::set_var("SSL_CERT_DIR", ANDROID_CA_DIRS) };
}

#[cfg(target_os = "ios")]
fn set_platform_roots(data_dir: &Path) {
    let path = data_dir.join(IOS_BUNDLE_NAME);
    let pem = pem_bundle(
        webpki_root_certs::TLS_SERVER_ROOT_CERTS
            .iter()
            .map(|c| -> &[u8] { c }),
    );
    if std::fs::write(&path, pem).is_ok() {
        // SAFETY: as above.
        unsafe { std::env::set_var("SSL_CERT_FILE", &path) };
    }
}

/// Desktop and test hosts: OpenSSL locations or the macOS keychain already work.
#[cfg(not(any(target_os = "android", target_os = "ios")))]
fn set_platform_roots(_data_dir: &Path) {}

/// Encodes DER certificates as one PEM bundle.
#[cfg_attr(not(target_os = "ios"), allow(dead_code))]
pub(crate) fn pem_bundle<'a>(certs: impl Iterator<Item = &'a [u8]>) -> String {
    let mut out = String::new();
    for der in certs {
        out.push_str("-----BEGIN CERTIFICATE-----\n");
        let b64 = base64(der);
        for line in b64.as_bytes().chunks(64) {
            out.push_str(std::str::from_utf8(line).expect("base64 is ASCII"));
            out.push('\n');
        }
        out.push_str("-----END CERTIFICATE-----\n");
    }
    out
}

/// Standard base64 with padding (RFC 4648).
fn base64(data: &[u8]) -> String {
    const ALPHABET: &[u8; 64] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    let mut out = String::with_capacity(data.len().div_ceil(3) * 4);
    for chunk in data.chunks(3) {
        let b = [
            chunk[0],
            *chunk.get(1).unwrap_or(&0),
            *chunk.get(2).unwrap_or(&0),
        ];
        let n = (u32::from(b[0]) << 16) | (u32::from(b[1]) << 8) | u32::from(b[2]);
        out.push(ALPHABET[(n >> 18) as usize & 63] as char);
        out.push(ALPHABET[(n >> 12) as usize & 63] as char);
        out.push(if chunk.len() > 1 {
            ALPHABET[(n >> 6) as usize & 63] as char
        } else {
            '='
        });
        out.push(if chunk.len() > 2 {
            ALPHABET[n as usize & 63] as char
        } else {
            '='
        });
    }
    out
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

    // RFC 4648 section 10 test vectors.
    #[test]
    fn base64_matches_rfc_4648_vectors() {
        assert_eq!(base64(b""), "");
        assert_eq!(base64(b"f"), "Zg==");
        assert_eq!(base64(b"fo"), "Zm8=");
        assert_eq!(base64(b"foo"), "Zm9v");
        assert_eq!(base64(b"foob"), "Zm9vYg==");
        assert_eq!(base64(b"fooba"), "Zm9vYmE=");
        assert_eq!(base64(b"foobar"), "Zm9vYmFy");
    }

    #[test]
    fn pem_wraps_at_64_columns_with_markers() {
        let der = [0u8; 100]; // 100 bytes -> 136 base64 chars -> lines of 64, 64, 8
        let pem = pem_bundle([&der[..], &der[..3]].into_iter());
        let lines: Vec<&str> = pem.lines().collect();
        assert_eq!(lines[0], "-----BEGIN CERTIFICATE-----");
        assert_eq!(lines[1].len(), 64);
        assert_eq!(lines[2].len(), 64);
        assert_eq!(lines[3], "AAAAAA=="); // 100 = 33 * 3 + 1: one padded group
        assert_eq!(lines[4], "-----END CERTIFICATE-----");
        assert_eq!(lines[6], "AAAA");
        assert_eq!(pem.matches("BEGIN CERTIFICATE").count(), 2);
    }
}
