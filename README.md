# Sandchart mobile

A native Flutter app for Android and iOS on top of the [Sandchart](https://github.com/kennnyz/sandchart)
Rust core. The UI is Flutter (no WebView); candles, ticks, SQLite, indicators and
replay come from the same Rust engine as the desktop app, through
[flutter_rust_bridge](https://github.com/fzyzcjy/flutter_rust_bridge).

## Layout

```
.
├── crates/ffi/                 Rust bridge crate (sandchart_ffi): thin API over the engine
├── third_party/sandchart/      Sandchart core crates, vendored at one upstream commit
├── app/                        Flutter app (sandchart_mobile)
│   ├── lib/
│   │   ├── app/                MaterialApp, app-wide BLoCs
│   │   ├── core/               di, router, network (Dio), error, usecase, engine, theme, layout, widgets
│   │   └── features/<name>/    data / domain / presentation per feature
│   ├── packages/
│   │   ├── sandchart_bridge/   generated Dart bindings + cargokit build glue
│   │   └── sandchart_chart/    pure chart engine (painters, gestures, scales)
│   ├── test/                   mirrors lib/
│   └── tool/                   check_layers.dart, check_licenses.dart
├── docs/architecture.md        rules every PR follows
├── scripts/bootstrap.sh        one-time setup
└── CONTRIBUTING.md             branch and PR workflow
```

## Quick start

Requirements: Flutter 3.50.x (Dart 3.14), Rust stable, Android SDK + NDK and/or Xcode.

```sh
git clone https://github.com/al-batol/sand-chart-mobile
cd sand-chart-mobile
./scripts/bootstrap.sh          # built-in wasm indicators, pub get
cd app && flutter run           # cargokit compiles the Rust core for the device
```

Tests without a device: `cargo test -p sandchart_ffi` and, in `app/`, `flutter test`.

See [docs/architecture.md](docs/architecture.md) and [CONTRIBUTING.md](CONTRIBUTING.md).

## Licence

MIT OR Apache-2.0, like Sandchart. See [NOTICE](NOTICE).
