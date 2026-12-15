//! The bridge between the Flutter app and the Sandchart engine.
//!
//! Everything under [`api`] is scanned by `flutter_rust_bridge_codegen`; the generated
//! Dart lives in `app/packages/sandchart_bridge`. Keep this crate thin: rules and data
//! belong to the upstream core crates, this crate only converts types and runs tasks.

pub mod api;
#[rustfmt::skip]
mod frb_generated;
mod runtime;
mod tls;
