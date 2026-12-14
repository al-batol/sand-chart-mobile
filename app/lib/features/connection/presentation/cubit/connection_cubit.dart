import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/connection/domain/entities/connection_status.dart';
import 'package:sandchart_mobile/features/connection/domain/usecases/watch_connection_status.dart';

/// App-wide (provided above the router). Shows the live / reconnecting /
/// offline dot on every screen.
@injectable
class ConnectionCubit extends Cubit<ConnectionStatus> {
  ConnectionCubit(this._watch) : super(ConnectionStatus.connecting);

  final WatchConnectionStatus _watch;
  StreamSubscription<void>? _sub;

  void start() {
    _sub ??= _watch(const NoParams()).listen(
      (result) => result.match((_) => emit(ConnectionStatus.offline), emit),
    );
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    await super.close();
  }
}
