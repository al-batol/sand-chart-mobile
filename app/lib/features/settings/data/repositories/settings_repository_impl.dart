import 'dart:async';
import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/engine/bridge_failure.dart';
import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/settings/data/datasources/settings_engine_data_source.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/app_settings.dart';
import 'package:sandchart_mobile/features/settings/domain/repositories/settings_repository.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._source);

  final SettingsDataSource _source;

  static Map<String, Object?> decode(List<SettingDto> dtos) => {
    for (final d in dtos) d.key: jsonDecode(d.valueJson),
  };

  @override
  Future<Either<Failure, AppSettings>> load() async {
    try {
      return Right(AppSettings(decode(await _source.settings())));
    } on Object catch (e) {
      return Left(failureFromError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> update(SettingUpdate update) async {
    try {
      await _source.setSetting(update.key, jsonEncode(update.value));
      return const Right(unit);
    } on Object catch (e) {
      return Left(failureFromError(e));
    }
  }

  /// Subscribes to changes before reading, so a write between the two is not
  /// lost, then folds each batch of changes into the last full view. Changes
  /// that arrive before the first read finishes are folded in after it.
  @override
  Stream<Either<Failure, AppSettings>> watch() {
    late final StreamController<Either<Failure, AppSettings>> out;
    StreamSubscription<List<SettingDto>>? changes;
    AppSettings? current;
    final early = <List<SettingDto>>[];

    void apply(List<SettingDto> batch) {
      current = current!.merge(decode(batch));
      out.add(Right(current!));
    }

    out = StreamController(
      onListen: () {
        changes = _source.watchSettings().listen(
          (batch) => current == null ? early.add(batch) : apply(batch),
          onError: (Object e) => out.add(Left(failureFromError(e))),
        );
        load().then((first) {
          if (out.isClosed) return;
          out.add(first);
          current = first.getOrElse((_) => AppSettings.defaults);
          early
            ..forEach(apply)
            ..clear();
        }).ignore();
      },
      onCancel: () async {
        await changes?.cancel();
        await out.close();
      },
    );
    return out.stream;
  }
}
