# Alerts (WP alerts, plan milestone M6)

Price and line alerts, created and fired by the Rust engine (upstream ADR 0007).

## How it fits

```
AlertsPage / CreateAlertSheet ─┐
AlertsListener (app builder) ──┤→ AlertsCubit (app-wide, main.dart)
                               │     → use cases → AlertsRepository → AlertsEngineDataSource → bridge
                               │     → NotifyFiredAlert / WatchAlertTaps → AlertNotifier → flutter_local_notifications
```

- The engine stores alerts in its SQLite, arms them and evaluates every live update. It keeps
  a 1m live stream open for each pair with an active alert (the chart's stream when it shows
  that pair). `SandchartEngine.open` starts this service (`run_alerts`).
- `AlertsRepository.watchAlerts` re-reads the list on every engine event, so alerts set by
  the MCP server or removed with a drawing appear too.
- A fired alert is stored inactive with its trigger time and price. The app shows an OS
  notification (title localised in `AlertsListener`), and the alert moves to "Triggered",
  where it can be re-armed.
- Tapping a notification opens `/chart/<symbol>/1h?source=<source>&level=<price>`; the chart
  marks the level. A notification that launches the app is delivered once the cubit listens.
- New alerts may use any price scale (the decimals typed); the engine rescales to the tick size.
- Line alerts (`LineTarget`) are created by the drawings feature with `CreateAlert`; this
  screen lists them and can re-arm and delete them.
- Other features open the form with `CreateAlertSheet.show(context, onSubmit:
  context.read<AlertsCubit>().create, instrument: ..., price: ...)`.

## Permission

The notification permission is asked when the user creates the first alert (Android 13+
`POST_NOTIFICATIONS`, iOS alert + sound), not at start-up. A refusal does not block the alert:
it still fires and shows in the list.

## Background behaviour (honest limits)

Alerts are evaluated by the engine inside the app process. They fire:

- while the app is in the foreground;
- while it is in the background **as long as the OS keeps the process alive**. Android usually
  keeps it for minutes to hours (less with battery savers); iOS suspends a backgrounded app
  within seconds, so on iOS background alerts effectively stop until the app is opened again.

When the app comes back, the engine re-arms from its store, but crossings that happened while
the process was suspended or killed are **not** detected afterwards (the engine compares
consecutive live updates). Not in this package, candidates for later:

- Android foreground service (persistent "Watching N alerts" notification) to keep the
  process and its WebSocket alive;
- iOS: no reliable equivalent without a server (BGAppRefreshTask runs rarely and briefly);
  server-side push would break Sandchart's "no server" design, so it needs a product decision.
- On resume, a catch-up check of the missed range against 1m candles.
