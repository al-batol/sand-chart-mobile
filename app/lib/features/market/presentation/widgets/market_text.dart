import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// A user-facing sentence for a market [Failure]. The technical message stays
/// in logs.
String marketFailureText(BuildContext context, Failure failure) {
  final l10n = context.l10n;
  return switch (failure) {
    ProviderFailure() || NetworkFailure() => l10n.marketErrorProvider,
    ModuleOffFailure() => l10n.marketErrorModuleOff,
    StorageFailure() => l10n.marketErrorStorage,
    _ => l10n.commonErrorTitle,
  };
}

/// `184` basis points as `+1.84%`, `-5` as `-0.05%`, `0` as `0.00%`.
/// Integer arithmetic only, like every other number of the app.
String formatChangeBp(int bp) {
  final sign = bp > 0 ? '+' : (bp < 0 ? '-' : '');
  final abs = bp.abs();
  final cents = (abs % 100).toString().padLeft(2, '0');
  return '$sign${abs ~/ 100}.$cents%';
}
