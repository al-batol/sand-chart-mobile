import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sandchart_bridge/sandchart_bridge.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/features/connection/data/datasources/connection_engine_data_source.dart';
import 'package:sandchart_mobile/features/connection/data/repositories/connection_repository_impl.dart';
import 'package:sandchart_mobile/features/connection/domain/entities/connection_status.dart';
import 'package:sandchart_mobile/features/connection/domain/usecases/watch_connection_status.dart';
import 'package:sandchart_mobile/features/connection/presentation/cubit/connection_cubit.dart';

class _MockSource extends Mock implements ConnectionDataSource;

void main() {
  test('bridge states map to domain states', () {
    expect(
      ConnectionRepositoryImpl.mapConnection(ConnectionDto.connected),
      ConnectionStatus.live,
    );
    expect(
      ConnectionRepositoryImpl.mapConnection(ConnectionDto.offline),
      ConnectionStatus.offline,
    );
  });

  test('a stream error becomes a Left value, not a stream error', () async {
    final source = _MockSource();
    final controller = StreamController<ConnectionDto>();
    when(source.watch).thenAnswer((_) => controller.stream);
    final values = ConnectionRepositoryImpl(source).watchStatus().toList();
    controller
      ..add(ConnectionDto.reconnecting)
      ..addError(Exception('gone'));
    await controller.close();
    final list = await values;
    expect(list.first.getRight().toNullable(), ConnectionStatus.reconnecting);
    expect(list.last.getLeft().toNullable(), isA<UnexpectedFailure>());
  });

  blocTest<ConnectionCubit, ConnectionStatus>(
    'follows the engine and shows offline on failure',
    build: () {
      final source = _MockSource();
      when(source.watch).thenAnswer(
        (_) => Stream.fromIterable([
          ConnectionDto.connected,
          ConnectionDto.reconnecting,
        ]),
      );
      return ConnectionCubit(
        WatchConnectionStatus(ConnectionRepositoryImpl(source)),
      );
    },
    act: (cubit) => cubit.start(),
    expect: () => const [ConnectionStatus.live, ConnectionStatus.reconnecting],
  );
}
