import 'package:equatable/equatable.dart';

/// Versions shown in Settings → About.
class AppInfo extends Equatable {
  const AppInfo({required this.bridgeVersion, required this.coreRevision});

  final String bridgeVersion;

  /// Full upstream Sandchart commit hash the core is built from.
  final String coreRevision;

  String get shortCoreRevision =>
      coreRevision.length > 7 ? coreRevision.substring(0, 7) : coreRevision;

  @override
  List<Object?> get props => [bridgeVersion, coreRevision];
}
