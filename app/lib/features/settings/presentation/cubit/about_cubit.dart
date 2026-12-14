import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/settings/domain/entities/app_info.dart';
import 'package:sandchart_mobile/features/settings/domain/usecases/get_app_info.dart';

part 'about_cubit.freezed.dart';

@freezed
sealed class AboutState with _$AboutState {
  const factory AboutState.initial() = AboutInitial;
  const factory AboutState.loading() = AboutLoading;
  const factory AboutState.ready(AppInfo info) = AboutReady;
  const factory AboutState.failure(String message) = AboutFailure;
}

/// Reference Cubit for the team: talks only to a use case, exposes an
/// explicit status (initial, loading, ready, failure).
@injectable
class AboutCubit extends Cubit<AboutState> {
  AboutCubit(this._getAppInfo) : super(const AboutState.initial());

  final GetAppInfo _getAppInfo;

  Future<void> load() async {
    emit(const AboutState.loading());
    final result = await _getAppInfo(const NoParams());
    emit(
      result.match(
        (failure) => AboutState.failure(failure.message),
        AboutState.ready,
      ),
    );
  }
}
