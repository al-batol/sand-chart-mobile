import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/di/injection.dart';
import 'package:sandchart_mobile/core/layout/responsive_builder.dart';
import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/core/widgets/status_views.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/features/market/presentation/bloc/search_bloc.dart';
import 'package:sandchart_mobile/features/market/presentation/cubit/watchlist_cubit.dart';
import 'package:sandchart_mobile/features/market/presentation/widgets/market_text.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// Full-screen pair search. Pops with the chosen [Instrument]:
///
/// ```dart
/// final pair = await context.push<Instrument>(AppRoutes.search);
/// ```
class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<SearchBloc>()..add(const SearchStarted()),
    child: const SearchView(),
  );
}

/// Split from [SearchPage] so widget tests can pump it with mocked BLoCs.
class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _changed(String query) {
    setState(() {}); // shows or hides the clear button
    context.read<SearchBloc>().add(SearchQueryChanged(query));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            hintText: l10n.marketSearchHint,
            border: InputBorder.none,
          ),
          onChanged: _changed,
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              tooltip: l10n.marketSearchClear,
              icon: const Icon(Icons.close),
              onPressed: () {
                _controller.clear();
                _changed('');
              },
            ),
        ],
      ),
      body: MaxWidthBox(
        child: BlocBuilder<SearchBloc, SearchState>(
          builder: (context, state) => Column(
            children: [
              if (state.syncing) const LinearProgressIndicator(),
              if (state.syncing || state.syncFailure != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Spacing.lg,
                    vertical: Spacing.sm,
                  ),
                  child: Text(
                    state.syncing
                        ? l10n.marketSearchSyncing
                        : l10n.marketSearchSyncFailed,
                    style: context.text.bodySmall,
                  ),
                ),
              Expanded(child: _Body(state: state)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state});

  final SearchState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (state.status) {
      SearchStatus.initial => MessageView(
        icon: Icons.search,
        title: l10n.marketSearchPrompt,
      ),
      SearchStatus.loading when state.results.isEmpty => const LoadingView(),
      SearchStatus.failure => ErrorView(
        message: marketFailureText(context, state.failure!),
        onRetry: () => context.read<SearchBloc>().add(const SearchRetried()),
      ),
      _ when state.results.isEmpty => MessageView(
        icon: Icons.search_off,
        title: l10n.marketSearchNoResults(state.query.trim()),
      ),
      _ => ListView.builder(
        itemCount: state.results.length,
        itemBuilder: (context, index) =>
            _ResultTile(instrument: state.results[index]),
      ),
    };
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.instrument});

  final Instrument instrument;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final inWatchlist = context.select<WatchlistCubit, bool>(
      (c) => c.state.contains(instrument.id),
    );
    return ListTile(
      title: Text(instrument.symbol, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${instrument.displayName} · ${instrument.source}',
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () => context.pop(instrument),
      trailing: IconButton(
        tooltip: inWatchlist
            ? l10n.marketRemoveFromWatchlist
            : l10n.marketAddToWatchlist,
        isSelected: inWatchlist,
        icon: const Icon(Icons.star_border),
        selectedIcon: Icon(Icons.star, color: context.tradingColors.alert),
        onPressed: () => context.read<WatchlistCubit>().toggle(instrument.id),
      ),
    );
  }
}
