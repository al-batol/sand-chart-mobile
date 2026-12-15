# Contributing

Several developers work on this repository in parallel, each on one work
package. These rules keep `main` green and merges painless.

## Setup

```sh
git clone https://github.com/al-batol/sand-chart-mobile
cd sand-chart-mobile
./scripts/bootstrap.sh
cargo install flutter_rust_bridge_codegen --version 2.13.0 --locked   # only if you touch crates/ffi
```

Tool versions (CI uses the same): Flutter 3.50.3 (Dart 3.14.3), Rust stable,
flutter_rust_bridge 2.13.0. Run Flutter commands from `app/`.

## Work packages and ownership

Each work package (WP) owns a set of folders. Stay inside yours. A change to a
**shared** path goes in its own small PR, named `chore(shared): ...`, so others
can rebase on it quickly.

| WP | Owns |
|---|---|
| chart-engine | `app/packages/sandchart_chart/` (except `src/indicators/`, `src/drawings/`) |
| chart | `app/lib/features/chart/`, `crates/ffi/src/api/chart.rs` |
| market | `app/lib/features/market/`, `crates/ffi/src/api/market.rs` |
| indicators | `app/lib/features/indicators/`, `crates/ffi/src/api/indicators.rs`, `app/packages/sandchart_chart/lib/src/indicators/` |
| drawings | `app/lib/features/drawings/`, `crates/ffi/src/api/drawings.rs`, `app/packages/sandchart_chart/lib/src/drawings/` |
| alerts | `app/lib/features/alerts/`, `crates/ffi/src/api/alerts.rs` |
| replay | `app/lib/features/replay/`, `crates/ffi/src/api/replay.rs` |
| settings-platform | `app/lib/features/settings/`, `app/lib/app/`, i18n, `.github/`, `scripts/`, device builds |

Shared paths (small separate PRs, reviewed by the lead): `app/lib/core/**`,
`app/pubspec.yaml`, `crates/ffi/src/api/{mod,dto,engine,meta}.rs`,
`crates/ffi/Cargo.toml`, `Cargo.toml`, `docs/`, this file.

Wiring that every feature needs is allowed in your feature PR when it is a few
lines: one route in `core/router/app_router.dart` + `routes.dart`, one
`pub mod <yours>;` line in `crates/ffi/src/api/mod.rs`, one export in
`sandchart_bridge.dart`.

## Branches

- `main` is protected and always green. Nobody pushes to it directly.
- Branch from the latest `main`: `feat/<wp>-<topic>`, `fix/<wp>-<topic>`,
  `chore/<topic>`. Examples: `feat/chart-live-stream`, `fix/market-search-debounce`.
- Short-lived branches: open a PR within a day or two. Big work is split into a
  sequence of PRs, each useful on its own and under about 1,000 changed lines
  (generated code excluded).
- Keep up to date with `git fetch origin && git rebase origin/main`. Do not merge
  `main` into your branch; do not force-push someone else's branch.

## Commits

- [Conventional Commits](https://www.conventionalcommits.org): `feat(chart): stream live candles`,
  `fix(market): debounce search`, `test(alerts): ...`, `chore(ci): ...`,
  `docs: ...`. The scope is the WP name.
- One logical change per commit. Messages say why, not only what.
- Author identity for this repository: `al-batol <127296481+al-batol@users.noreply.github.com>`
  (`git config user.name al-batol` and `git config user.email 127296481+al-batol@users.noreply.github.com`).
  No `Co-Authored-By` or other trailers.

## Pull requests

1. Fill in the PR template. Title = Conventional Commit of the change.
2. CI must be green: Rust (fmt, clippy `-D warnings`, tests, bridge codegen
   check), Flutter (format, analyze, layer check, licence check, tests),
   Android build. iOS builds run on `main`.
3. Review by the lead. Address comments with new commits; they are squashed on merge.
4. **Squash merge** into `main`, delete the branch.
5. After a shared PR merges, every open branch rebases on `main`.

## Generated code

- `*.freezed.dart`, `*.g.dart`, `injection.config.dart`: run
  `dart run build_runner build -d` in `app/` and commit the output.
- Bridge: after changing `crates/ffi/src/api/`, run
  `flutter_rust_bridge_codegen generate` in `app/packages/sandchart_bridge` and commit
  both the Rust (`crates/ffi/src/frb_generated.rs`) and Dart output.
- **Merge conflict in a generated file:** never edit it by hand. Take `main`'s
  version, rebase, and regenerate.

## Code rules

The binding rules are in [docs/architecture.md](docs/architecture.md). In short:

- Clean Architecture per feature, BLoC/Cubit in presentation, use cases return
  `Either<Failure, T>`. `dart run tool/check_layers.dart` fails the build on a
  broken boundary.
- Design system only: theme colours and `core/theme/tokens.dart` sizes, no
  `Colors.*`, `Color(0x..)`, literal paddings, radii or font sizes in features.
- Responsive: every screen works on phone portrait and landscape and tablet, in
  light and dark, at text scale 2.0.
- Exact money: prices and volumes stay `int` ticks + scale; format with
  `formatTicks`.
- Strings the user sees go through localisation: `context.l10n.<key>` from
  `package:sandchart_mobile/l10n/l10n.dart`. Add the key with an `@key`
  description to `app/lib/l10n/arb/app_en.arb` and its translation to `app_ru.arb`,
  prefixed with your WP (`chartLoadOlder`, `alertsCreate`), run `flutter gen-l10n`
  in `app/` and commit the generated `lib/l10n/gen/`. A test fails when a locale
  misses a key. ARB conflicts: keep both sides' keys, then regenerate.
- Every Dart package added must be under MIT, Apache-2.0, BSD-2/3, ISC, Zlib or
  Unicode-3.0 (`dart run tool/check_licenses.dart`). Rust crates must pass
  upstream's `cargo deny` licence list.

## Tests

- Domain: each use case against a mocked repository (`mocktail`).
- Data: mappers, repositories turning errors into `Failure`s, Dio code against
  `http_mock_adapter`.
- Presentation: every BLoC/Cubit with `bloc_test`; pages with a mocked BLoC in
  both themes and on phone and tablet sizes (`test/helpers/pump_app.dart`).
- Rust: tests in `crates/ffi` for every new API function. Fixtures are computed
  by hand, never by the code under test.
- Run only what you changed while iterating; CI runs everything.

## Updating the Sandchart core

The core crates are vendored in `third_party/sandchart` at one upstream commit
(see its `VENDORED.md`). This repository uses SHA-256 git objects, so a
submodule of the SHA-1 upstream is not possible. Never edit files there. To move
to a new upstream commit, in a PR of its own (`chore(shared): vendor sandchart <short sha>`):

```sh
scripts/vendor_sandchart.sh <full sha>
sed -i 's/CORE_REVISION: &str = ".*"/CORE_REVISION: \&str = "<full sha>"/' crates/ffi/src/api/dto.rs
./scripts/bootstrap.sh && cargo test -p sandchart_ffi
```

Changes the core itself needs are proposed upstream to kennnyz/sandchart first,
as small PRs that also make sense for desktop.
