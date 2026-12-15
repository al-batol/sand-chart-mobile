# Architecture

The full plan is the "Sandchart mobile: Flutter app plan" doc. This file is the
short, binding version for code review. `app/tool/check_layers.dart` enforces
the rules marked (CI).

## Layers

Feature-first Clean Architecture. Each feature in `app/lib/features/<name>/` has:

| Layer | Holds | May import | Must not import |
|---|---|---|---|
| `domain/` | entities, repository interfaces, use cases | pure Dart, `fpdart`, `equatable`, `injectable`, `core/error`, `core/usecase`, other features' `domain/` | Flutter, `material_ui`, Dio, `sandchart_bridge`, own `data/` or `presentation/` (CI) |
| `data/` | data sources, models/mappers, repository implementations | own `domain/`, `sandchart_bridge`, Dio, `core/engine`, `core/network` | own `presentation/`, widgets (CI) |
| `presentation/` | pages, widgets, BLoCs/Cubits | own `domain/`, `core/*`, `sandchart_chart`, other features' `domain/` and `presentation/widgets/` | own `data/`, Dio, `sandchart_bridge` (CI) |

Other rules:

- `core/` never imports `features/`, except `core/router/` and `core/di/`, which compose the app (CI).
- A feature never imports another feature's `data/`, BLoCs or pages (CI). Share entities through `domain/`; share UI through `presentation/widgets/`.
- `sandchart_chart` imports nothing from the app, BLoC or the bridge. The app hands it a `ChartStyle` (`context.chartStyle`).

## Flow of a call

```
Widget → BLoC/Cubit → UseCase → Repository (interface, domain)
                                   ↑ implemented in data/
                       RepositoryImpl → DataSource → sandchart_bridge (Rust) or Dio
```

- Use cases return `Future<Either<Failure, T>>` or `Stream<Either<Failure, T>>` (`core/usecase`). No exception crosses the repository boundary: data sources may throw, repositories catch and map to a `Failure` (`core/error/failures.dart`).
- BLoCs and Cubits talk only to use cases. States are `freezed` sealed classes with an explicit status (initial, loading, ready, failure).
- Bloc for event streams with concurrency rules (chart, replay; use `bloc_concurrency`), Cubit for simple actions.
- Frame-rate state (viewport, crosshair, drag) lives in a `ChangeNotifier` controller in `sandchart_chart`, never in BLoC.
- The engine is the single source of truth: BLoCs hold a view of engine data, never a second copy.
- App-wide BLoCs (connection, settings, watchlist, alerts) are created in `main.dart` and provided above the router; feature BLoCs are created per route with `getIt<...>()`.

## Reference slices

Copy these when starting a feature:

- `features/settings` (About): sync bridge call → repository → use case → Cubit → page, with tests at every layer.
- `features/connection`: engine stream → broadcast stream → `Stream<Either<...>>` → app-wide Cubit → shared widget.

## Rust bridge

- `crates/ffi/src/api/` is the only Rust that Dart sees. Keep it thin: convert types, call the engine, map `EngineError` to `BridgeError { kind, message }`.
- Prices and volumes cross as `i64` ticks plus the instrument's `price_scale` / `qty_scale`. Never convert money to `double`; format with `formatTicks` from `sandchart_chart`.
- Calls that await the engine block on the shared tokio runtime from flutter_rust_bridge's worker pool. Streams use `StreamSink` and stop when Dart cancels.
- After changing `crates/ffi/src/api/`, run `flutter_rust_bridge_codegen generate` in `app/packages/sandchart_bridge` and commit the Rust and Dart output together (CI checks).
- Only data sources and `core/engine/` import `sandchart_bridge`.

## Networking

- Market data (Binance REST and WebSocket) stays in the Rust core.
- Dio (`core/network/dio_client.dart`, one instance from get_it) is for non-market HTTP: indicator downloads, release notes. Its `HostAllowListInterceptor` refuses any host that no enabled engine module declares. Map errors with `mapDioException`.

## Design system and responsive layout

All of it lives in `app/lib/core/theme/` and `app/lib/core/layout/`.

- Colours: `context.colors` (Material `ColorScheme`), `context.chartColors` (canvas), `context.tradingColors` (bullish, bearish, live, offline...). Never `Colors.*` (except `transparent`) or `Color(0x...)` in features (CI). Only `core/theme/` may import `palette.dart` (CI).
- Sizes: `Spacing`, `Gap`, `Radii`, `Sizes`, `Motion`, `Opacities` in `tokens.dart`. No literal paddings, radii, gaps or font sizes in features (CI). A reviewed exception carries `// design-system: allow` with a reason.
- Text: `context.text.*` styles; live numbers use `AppTypography.numeric`. Text scaling is respected (clamped to 0.85–2.0 in `app.dart`); every screen must lay out at 2.0.
- Components are themed in `app_theme.dart`. Use plain Material widgets; do not style them locally.
- Light and dark themes are both required. Widget tests pump both.
- Touch targets are at least `Sizes.minTouchTarget` (48 dp).
- Responsive: `WindowSize` (compact < 600, medium < 840, expanded ≥ 840 dp) from `context.windowSize` or `ResponsiveBuilder`. The shell switches bottom bar ↔ navigation rail by itself. Pages use `context.pageMargin`, `MaxWidthBox` for readable widths, and offer two panes on expanded windows where it helps (chart + watchlist).
- Test at least: phone portrait 390×844, phone landscape 844×390, tablet 1024×1366.
