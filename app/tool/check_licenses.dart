// Fails when a Dart package the app depends on is not under a licence on
// Sandchart's allow list (deny.toml upstream): MIT, Apache-2.0, BSD-2/3,
// ISC, Zlib, Unicode-3.0. Run from app/ after `flutter pub get`:
//
//   dart run tool/check_licenses.dart
//
// A package that needs an exception goes in _reviewed with a written reason.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

const _reviewed = <String, String>{
  // 'package_name': 'why it is acceptable',
  'dbus':
      'MPL-2.0, transitive via flutter_local_notifications_linux (alerts). '
      'Used only by the Linux desktop implementation, which this app does not '
      'build, so it is never in an Android or iOS binary; unmodified.',
};

String? classify(String text) {
  final t = text.toLowerCase();
  if (t.contains('apache license') && t.contains('version 2.0')) {
    return 'Apache-2.0';
  }
  if (t.contains('permission is hereby granted, free of charge')) return 'MIT';
  if (t.contains('redistribution and use in source and binary forms')) {
    return 'BSD';
  }
  if (t.contains('permission to use, copy, modify, and/or distribute')) {
    return 'ISC';
  }
  if (t.contains("this software is provided 'as-is'")) return 'Zlib';
  if (t.contains('unicode') && t.contains('license')) return 'Unicode';
  return null;
}

void main() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) {
    stderr.writeln('run `flutter pub get` first (from app/)');
    exit(2);
  }
  final json = jsonDecode(config.readAsStringSync()) as Map<String, dynamic>;
  final packages = (json['packages'] as List).cast<Map<String, dynamic>>();
  final base = config.parent.uri;
  final bad = <String>[];
  final seen = <String, int>{};
  for (final p in packages) {
    final name = p['name'] as String;
    final rootUri = p['rootUri'] as String;
    final root = base.resolve(rootUri.endsWith('/') ? rootUri : '$rootUri/');
    final dir = Directory.fromUri(root);
    // Flutter SDK packages and our own are BSD-3 / MIT OR Apache-2.0.
    if (dir.path.contains('/flutter/packages/') ||
        dir.path.contains('/flutter/bin/cache/')) {
      continue;
    }
    if (name == 'sandchart_mobile' || name.startsWith('sandchart_')) continue;
    if (_reviewed.containsKey(name)) continue;
    final licence = ['LICENSE', 'LICENSE.md', 'LICENSE.txt', 'COPYING']
        .map((f) => File.fromUri(root.resolve(f)))
        .where((f) => f.existsSync())
        .map((f) => classify(f.readAsStringSync()))
        .firstWhere((c) => c != null, orElse: () => null);
    if (licence == null) {
      bad.add(name);
    } else {
      seen[licence] = (seen[licence] ?? 0) + 1;
    }
  }
  print('licences: $seen');
  if (bad.isEmpty) {
    print('licence check: OK');
    return;
  }
  print('not on the allow list or no LICENSE found: ${bad.join(', ')}');
  exit(1);
}
