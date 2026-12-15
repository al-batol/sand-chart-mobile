import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sandchart_mobile/app/app.dart';
import 'package:sandchart_mobile/core/di/injection.dart';
import 'package:sandchart_mobile/core/router/app_router.dart';
import 'package:sandchart_mobile/core/router/routes.dart';
import 'package:sandchart_mobile/core/usecase/usecase.dart';
import 'package:sandchart_mobile/features/alerts/presentation/cubit/alerts_cubit.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/chart/domain/usecases/last_chart_usecases.dart';
import 'package:sandchart_mobile/features/connection/presentation/cubit/connection_cubit.dart';
import 'package:sandchart_mobile/features/market/presentation/cubit/watchlist_cubit.dart';
import 'package:sandchart_mobile/features/settings/presentation/cubit/settings_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies(); // opens the Rust engine (CoreModule.engine)
  final start = await _startLocation();
  runApp(
    BlocProvider(
      create: (_) => getIt<WatchlistCubit>()..load().ignore(),
      child: SandchartApp(
        connectionCubit: getIt<ConnectionCubit>()..start(),
        settingsCubit: getIt<SettingsCubit>()..start(),
        alertsCubit: getIt<AlertsCubit>()..start(),
        router: createRouter(initialLocation: start),
      ),
    ),
  );
}

/// The last opened chart (shared with desktop), unless the user turned
/// "restore last chart" off; `null` opens the default chart.
Future<String?> _startLocation() async {
  final result = await getIt<GetLastChart>()(const NoParams());
  final last = result.toNullable();
  final id = last?.id;
  if (last == null || !last.restore || id == null) return null;
  return AppRoutes.chart(
    id.symbol,
    last.timeframe.code,
    source: id.source == InstrumentId.defaultSource ? null : id.source,
  );
}
