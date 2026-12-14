/// Decides which hosts the Dart side may contact. Sandchart promises that no
/// request goes to a host that no enabled module declares; the engine knows
/// those hosts, so the implementation lives in `core/engine/`.
abstract interface class HostPolicy {
  Future<bool> allows(String host);
}

/// Allows a fixed set of hosts. For tests and for the engine-less web build.
class StaticHostPolicy implements HostPolicy {
  const StaticHostPolicy(this.hosts);

  final Set<String> hosts;

  @override
  Future<bool> allows(String host) async => matches(hosts, host);

  /// `*.example.com` matches every host under `example.com`, as in the core.
  static bool matches(Iterable<String> patterns, String host) {
    final h = host.toLowerCase();
    for (final p in patterns) {
      final pattern = p.toLowerCase();
      if (pattern.startsWith('*.')) {
        if (h.endsWith(pattern.substring(1))) return true;
      } else if (pattern == h) {
        return true;
      }
    }
    return false;
  }
}
