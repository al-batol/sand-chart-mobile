#!/usr/bin/env sh
# One-time setup after cloning, and after every re-vendor of third_party/sandchart.
#   1. build the core's built-in WebAssembly indicators, which it embeds with include_bytes!
#   2. fetch Dart packages
set -eu
cd "$(dirname "$0")/.."

rustup target add wasm32-wasip2 >/dev/null
cargo build --release --locked --target wasm32-wasip2 \
  --manifest-path third_party/sandchart/indicators/Cargo.toml

if command -v flutter >/dev/null 2>&1; then
  (cd app/packages/sandchart_chart && flutter pub get)
  (cd app/packages/sandchart_bridge && flutter pub get)
  (cd app && flutter pub get)
fi
echo "bootstrap done"
