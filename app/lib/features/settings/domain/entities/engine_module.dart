import 'package:equatable/equatable.dart';

enum ModuleSwitch {
  /// Always on; the user cannot turn it off.
  fixed,

  /// On until turned off.
  defaultOn,

  /// Off until turned on.
  optIn,
}

enum HostRole { primary, fallback, onDemand }

/// A host a module contacts. `purpose` is a stable id (`market_data`,
/// `live_candles`, `update_check`, `update_file`) that the UI translates.
class ModuleHost extends Equatable {
  const ModuleHost({
    required this.scheme,
    required this.name,
    required this.port,
    required this.role,
    required this.purpose,
  });

  final String scheme;
  final String name;
  final int port;
  final HostRole role;
  final String purpose;

  /// `https://github.com`, with the port only when it is not the default.
  String get address {
    final standard = (scheme == 'https' || scheme == 'wss') ? 443 : 80;
    return port == standard ? '$scheme://$name' : '$scheme://$name:$port';
  }

  @override
  List<Object?> get props => [scheme, name, port, role, purpose];
}

/// A data module of the engine (Binance, updates...) and its state.
class EngineModule extends Equatable {
  const EngineModule({
    required this.id,
    required this.switchKind,
    required this.enabled,
    required this.cachedCandles,
    required this.hosts,
    required this.sources,
  });

  final String id;
  final ModuleSwitch switchKind;
  final bool enabled;
  final int cachedCandles;
  final List<ModuleHost> hosts;
  final List<String> sources;

  bool get canToggle => switchKind != ModuleSwitch.fixed;

  /// Data can be cleared only while the module is off, and only if it caches any.
  bool get canClear => !enabled && sources.isNotEmpty;

  EngineModule copyWith({bool? enabled, int? cachedCandles}) => EngineModule(
    id: id,
    switchKind: switchKind,
    enabled: enabled ?? this.enabled,
    cachedCandles: cachedCandles ?? this.cachedCandles,
    hosts: hosts,
    sources: sources,
  );

  @override
  List<Object?> get props => [
    id,
    switchKind,
    enabled,
    cachedCandles,
    hosts,
    sources,
  ];
}
