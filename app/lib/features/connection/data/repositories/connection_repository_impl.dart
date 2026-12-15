import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/connection/data/datasources/connection_engine_data_source.dart';
import 'package:sandchart_mobile/features/connection/domain/entities/connection_status.dart';
import 'package:sandchart_mobile/features/connection/domain/repositories/connection_repository.dart';

@LazySingleton(as: ConnectionRepository)
class ConnectionRepositoryImpl implements ConnectionRepository {
  const ConnectionRepositoryImpl(this._source);

  final ConnectionDataSource _source;

  @override
  Stream<Either<Failure, ConnectionStatus>> watchStatus() =>
      _source.watch().transform(
        StreamTransformer<
          ConnectionDto,
          Either<Failure, ConnectionStatus>
        >.fromHandlers(
          handleData: (dto, sink) => sink.add(Right(mapConnection(dto))),
          handleError: (e, _, sink) => sink.add(Left(UnexpectedFailure('$e'))),
        ),
      );

  static ConnectionStatus mapConnection(ConnectionDto dto) => switch (dto) {
    ConnectionDto.connecting => ConnectionStatus.connecting,
    ConnectionDto.connected => ConnectionStatus.live,
    ConnectionDto.reconnecting => ConnectionStatus.reconnecting,
    ConnectionDto.offline => ConnectionStatus.offline,
  };
}
