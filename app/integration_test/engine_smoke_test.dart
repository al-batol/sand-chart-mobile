// M1 spike check on a real device or emulator: the native library loads, the
// engine opens its database in the app folder, settings round-trip through
// SQLite, and Binance candles arrive over the network.
//
//   cd app && flutter test integration_test -d <device>
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';
import 'package:sandchart_mobile/core/engine/engine_handle.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late EngineHandle handle;

  setUpAll(() async => handle = await EngineHandle.open());

  test('the engine opens and lists its modules', () async {
    final hosts = await handle.engine.allowedHosts();
    expect(hosts, isNotEmpty);
  });

  test(
    'loads real BTCUSDT 1h candles from Binance',
    () => _explained(() async {
      await handle.engine.syncInstruments(source: 'binance');
      final page = await handle.engine.loadChart(
        source: 'binance',
        symbol: 'BTCUSDT',
        timeframe: '1h',
      );
      expect(page.moduleOff, isNull);
      expect(
        page.warning,
        isNull,
        reason: 'the provider failed: ${page.warning}',
      );
      expect(page.candles.length, greaterThan(100));
      final last = page.candles.last;
      expect(last.high, greaterThanOrEqualTo(last.low));
      // The newest bar is at most two hours old.
      final age = DateTime.now().millisecondsSinceEpoch - last.openTime;
      expect(age, lessThan(const Duration(hours: 2).inMilliseconds));

      final older = await handle.engine.loadChart(
        source: 'binance',
        symbol: 'BTCUSDT',
        timeframe: '1h',
        before: page.candles.first.openTime,
      );
      expect(older.candles, isNotEmpty);
      expect(
        older.candles.last.openTime,
        lessThan(page.candles.first.openTime),
      );
    }),
  );
}

/// Fails with the engine's message instead of "Instance of 'BridgeError'".
Future<void> _explained(Future<void> Function() body) async {
  try {
    await body();
  } on BridgeError catch (e) {
    fail('${e.kind}: ${e.message}');
  }
}
