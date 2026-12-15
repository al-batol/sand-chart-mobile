import 'package:sandchart_mobile/core/engine/engine_handle.dart';
import 'package:sandchart_mobile/core/network/host_policy.dart';

/// Allows exactly the hosts that the enabled engine modules declare. The list
/// is cached for [ttl] so a module switched in Settings applies quickly
/// without asking the engine on every request.
class EngineHostPolicy implements HostPolicy {
  EngineHostPolicy(this._handle, {this.ttl = const Duration(seconds: 30)});

  final EngineHandle _handle;
  final Duration ttl;
  List<String>? _hosts;
  DateTime? _fetchedAt;

  @override
  Future<bool> allows(String host) async {
    final now = DateTime.now();
    if (_hosts == null || now.difference(_fetchedAt!) > ttl) {
      _hosts = await _handle.engine.allowedHosts();
      _fetchedAt = now;
    }
    return StaticHostPolicy.matches(_hosts!, host);
  }

  void invalidate() => _hosts = null;
}
