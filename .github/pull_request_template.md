## What

<!-- One concern per PR. Link the work package, e.g. "WP-chart-render". -->

## Why

## How it was tested

<!-- Commands you ran and their result. Screenshots for UI (dark + light, phone + tablet). -->

## Checklist

- [ ] Stays inside my work package's folders, or the shared change is in its own PR
- [ ] Tests for every new use case, repository, BLoC/Cubit and page
- [ ] `flutter analyze`, `dart format`, `dart run tool/check_layers.dart` pass locally
- [ ] Generated code committed (build_runner, flutter_rust_bridge) if I changed annotated classes or `crates/ffi/src/api`
- [ ] Design tokens and theme only: no raw colours or literal sizes
- [ ] Works in light and dark, phone and tablet, text scale 2.0
