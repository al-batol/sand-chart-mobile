import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sandchart_mobile/app/app.dart';
import 'package:sandchart_mobile/core/di/injection.dart';
import 'package:sandchart_mobile/features/alerts/presentation/cubit/alerts_cubit.dart';
import 'package:sandchart_mobile/features/connection/presentation/cubit/connection_cubit.dart';
import 'package:sandchart_mobile/features/market/presentation/cubit/watchlist_cubit.dart';
import 'package:sandchart_mobile/features/settings/presentation/cubit/settings_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies(); // opens the Rust engine (CoreModule.engine)
  runApp(
    BlocProvider(
      create: (_) => getIt<WatchlistCubit>()..load().ignore(),
      child: SandchartApp(
        connectionCubit: getIt<ConnectionCubit>()..start(),
        settingsCubit: getIt<SettingsCubit>()..start(),
        alertsCubit: getIt<AlertsCubit>()..start(),
      ),
    ),
  );
}
