// Enforces Clean Architecture boundaries and the design-system rules.
//
//   dart run tool/check_layers.dart        (from app/)
//
// Exit code 1 and one line per violation when a rule is broken. CI runs it on
// every PR. Rules are documented in docs/architecture.md and CONTRIBUTING.md.
// ignore_for_file: avoid_print

import 'dart:io';

final _import = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);
const _pkg = 'package:sandchart_mobile/';

class Violation {
  Violation(this.file, this.line, this.rule);
  final String file;
  final int line;
  final String rule;
  @override
  String toString() => '$file:$line  $rule';
}

/// Feature name and layer of a path under lib/features/, or null.
(String, String)? _featureLayer(String rel) {
  final m = RegExp('^lib/features/([^/]+)/(domain|data|presentation)/')
      .firstMatch(rel);
  return m == null ? null : (m.group(1)!, m.group(2)!);
}

/// Resolves an import to a path relative to app/ when it points into this app.
String? _target(String fromRel, String uri) {
  if (uri.startsWith(_pkg)) return 'lib/${uri.substring(_pkg.length)}';
  if (uri.startsWith('package:') || uri.startsWith('dart:')) return null;
  final base = File(fromRel).parent.uri;
  return base.resolve(uri).toFilePath();
}

List<Violation> checkFile(String rel, String source) {
  final out = <Violation>[];
  final lines = source.split('\n');
  int lineOf(int offset) =>
      '\n'.allMatches(source.substring(0, offset)).length + 1;

  final from = _featureLayer(rel);
  final inCore = rel.startsWith('lib/core/');
  final coreMayComposeFeatures =
      rel.startsWith('lib/core/router/') || rel.startsWith('lib/core/di/');

  for (final m in _import.allMatches(source)) {
    final uri = m.group(1)!;
    final line = lineOf(m.start);
    void flag(String rule) => out.add(Violation(rel, line, '$rule ($uri)'));

    if (from != null) {
      final (feature, layer) = from;
      if (layer == 'domain') {
        if (uri.startsWith('package:flutter') ||
            uri.startsWith('package:material_ui') ||
            uri.startsWith('package:flutter_bloc')) {
          flag('domain must be pure Dart: no Flutter');
        }
        if (uri.startsWith('package:dio')) flag('domain must not import Dio');
        if (uri.startsWith('package:sandchart_bridge')) {
          flag('domain must not import the bridge');
        }
      }
      if (layer == 'presentation') {
        if (uri.startsWith('package:dio')) {
          flag('presentation must not import Dio');
        }
        if (uri.startsWith('package:sandchart_bridge')) {
          flag('presentation must not import the bridge');
        }
      }
      if (layer == 'data' &&
          (uri.startsWith('package:material_ui') ||
              uri.startsWith('package:flutter/material'))) {
        flag('data must not import widgets');
      }
      final target = _target(rel, uri);
      if (target != null) {
        final to = _featureLayer(target);
        if (to != null) {
          final (toFeature, toLayer) = to;
          if (toFeature == feature) {
            if (layer == 'domain' && toLayer != 'domain') {
              flag('domain must not depend on $toLayer');
            }
            if (layer == 'data' && toLayer == 'presentation') {
              flag('data must not depend on presentation');
            }
            if (layer == 'presentation' && toLayer == 'data') {
              flag('presentation must not depend on data');
            }
          } else if (toLayer == 'domain') {
            // Allowed: shared entities such as Instrument or Candle.
          } else if (layer == 'presentation' &&
              target.startsWith(
                'lib/features/$toFeature/presentation/widgets/',
              )) {
            // Allowed: a feature's public widgets (e.g. ConnectionIndicator).
          } else {
            flag(
              "features may only use another feature's domain or "
              'presentation/widgets, not $toFeature/$toLayer',
            );
          }
        }
        if (target.startsWith('lib/core/theme/palette.dart') &&
            !rel.startsWith('lib/core/theme/')) {
          flag('use theme colours, not the raw palette');
        }
      }
    }

    if (inCore && !coreMayComposeFeatures) {
      final target = _target(rel, uri);
      if (target != null && target.startsWith('lib/features/')) {
        flag(
          'core must not import features (only core/router and core/di compose them)',
        );
      }
    }
  }

  // Design system: no raw colours or literal sizes in features.
  if (from != null) {
    final rules = <RegExp, String>{
      RegExp(r'\bColor\(0x'):
          'raw Color: use context.colors / chartColors / tradingColors',
      RegExp(r'\bColors\.(?!transparent\b)'): 'raw Colors.*: use the theme',
      RegExp(
        r'EdgeInsets\.(all|symmetric|only|fromLTRB)\([^)]*\b\d+(\.\d+)?\b',
      ): 'literal padding: use Spacing tokens',
      RegExp(r'fontSize:\s*\d'): 'literal font size: use context.text styles',
      RegExp(r'BorderRadius\.circular\(\s*\d'):
          'literal radius: use Radii tokens',
      RegExp(r'SizedBox\((width|height):\s*\d'):
          'literal gap: use Gap / Spacing / Sizes tokens',
    };
    for (var i = 0; i < lines.length; i++) {
      final l = lines[i];
      if (l.trimLeft().startsWith('//')) continue;
      if (l.contains('design-system: allow')) {
        continue; // explicit, reviewed exception
      }
      rules.forEach((re, rule) {
        if (re.hasMatch(l)) out.add(Violation(rel, i + 1, rule));
      });
    }
  }
  return out;
}

void main(List<String> args) {
  final root = Directory(args.isNotEmpty ? args.first : '.');
  final lib = Directory('${root.path}/lib');
  if (!lib.existsSync()) {
    stderr.writeln('run from app/ (no lib/ here)');
    exit(2);
  }
  final violations = <Violation>[];
  for (final f in lib.listSync(recursive: true).whereType<File>()) {
    if (!f.path.endsWith('.dart')) continue;
    if (f.path.endsWith('.g.dart') ||
        f.path.endsWith('.freezed.dart') ||
        f.path.endsWith('.config.dart')) {
      continue;
    }
    final rel = f.path.substring(root.path.length + 1).replaceAll(r'\', '/');
    violations.addAll(checkFile(rel, f.readAsStringSync()));
  }
  if (violations.isEmpty) {
    print('layer check: OK');
    return;
  }
  violations.forEach(print);
  print(
    '\nlayer check: ${violations.length} violation(s). See docs/architecture.md.',
  );
  exit(1);
}
