import 'package:material_ui/material_ui.dart';

import 'package:sandchart_mobile/core/error/failures.dart';
import 'package:sandchart_mobile/core/layout/breakpoints.dart';
import 'package:sandchart_mobile/core/layout/responsive_builder.dart';
import 'package:sandchart_mobile/core/theme/theme_context.dart';
import 'package:sandchart_mobile/core/theme/tokens.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/decimal_price.dart';
import 'package:sandchart_mobile/features/alerts/domain/entities/price_alert.dart';
import 'package:sandchart_mobile/features/alerts/presentation/widgets/alert_text.dart';
import 'package:sandchart_mobile/features/chart/domain/entities/instrument.dart';
import 'package:sandchart_mobile/l10n/l10n.dart';

/// Sends a new alert; returns the failure, or `null` on success.
typedef SubmitAlert = Future<Failure?> Function(NewAlert alert);

/// The form for a price alert. Other features (the chart's long-press menu)
/// open it with [CreateAlertSheet.show] and a pair and price filled in.
class CreateAlertSheet extends StatefulWidget {
  const CreateAlertSheet({
    required this.onSubmit,
    this.instrument,
    this.price,
    super.key,
  });

  final SubmitAlert onSubmit;
  final InstrumentId? instrument;

  /// A decimal price to start from, such as `42000.5`.
  final String? price;

  /// Opens the sheet; completes with whether an alert was created.
  static Future<bool> show(
    BuildContext context, {
    required SubmitAlert onSubmit,
    InstrumentId? instrument,
    String? price,
  }) async =>
      await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        useSafeArea: true,
        builder: (_) => CreateAlertSheet(
          onSubmit: onSubmit,
          instrument: instrument,
          price: price,
        ),
      ) ??
      false;

  @override
  State<CreateAlertSheet> createState() => _CreateAlertSheetState();
}

class _CreateAlertSheetState extends State<CreateAlertSheet> {
  final _form = GlobalKey<FormState>();
  late final _pair = TextEditingController(text: _pairText(widget.instrument));
  late final _price = TextEditingController(text: widget.price ?? '');
  AlertDirection _direction = AlertDirection.cross;
  var _busy = false;
  String? _error;

  static String _pairText(InstrumentId? id) => switch (id) {
    null => '',
    InstrumentId(source: InstrumentId.defaultSource, :final symbol) => symbol,
    final id => id.key,
  };

  @override
  void dispose() {
    _pair.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final id = InstrumentId.tryParse(_pair.text.trim().toUpperCase())!;
    final price = DecimalPrice.tryParse(_price.text)!;
    setState(() {
      _busy = true;
      _error = null;
    });
    final failure = await widget.onSubmit(
      NewAlert(
        instrument: InstrumentId(
          source: id.source.toLowerCase(),
          symbol: id.symbol,
        ),
        priceScale: price.scale,
        target: PriceTarget(price.ticks),
        direction: _direction,
      ),
    );
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _busy = false;
        _error = context.alertFailure(failure);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MaxWidthBox(
      child: Padding(
        padding: EdgeInsets.only(
          left: context.pageMargin,
          right: context.pageMargin,
          bottom: MediaQuery.viewInsetsOf(context).bottom + Spacing.lg,
        ),
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.alertsNew, style: context.text.titleLarge),
                Gap.lg,
                TextFormField(
                  controller: _pair,
                  decoration: InputDecoration(labelText: l10n.alertsPair),
                  textCapitalization: TextCapitalization.characters,
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      InstrumentId.tryParse((v ?? '').trim()) == null
                      ? l10n.alertsInvalidPair
                      : null,
                ),
                Gap.md,
                TextFormField(
                  controller: _price,
                  decoration: InputDecoration(labelText: l10n.alertsPrice),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (v) => DecimalPrice.tryParse(v ?? '') == null
                      ? l10n.alertsInvalidPrice
                      : null,
                ),
                Gap.lg,
                Text(l10n.alertsDirection, style: context.text.labelLarge),
                Gap.sm,
                SegmentedButton<AlertDirection>(
                  segments: [
                    for (final d in AlertDirection.values)
                      ButtonSegment(
                        value: d,
                        label: Text(context.alertDirection(d)),
                      ),
                  ],
                  selected: {_direction},
                  onSelectionChanged: (s) =>
                      setState(() => _direction = s.single),
                ),
                if (_error != null) ...[
                  Gap.md,
                  Text(
                    _error!,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.error,
                    ),
                  ),
                ],
                Gap.lg,
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: Spacing.sm,
                  runSpacing: Spacing.sm,
                  children: [
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => Navigator.of(context).pop(false),
                      child: Text(l10n.alertsCancel),
                    ),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: Text(l10n.alertsCreate),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
