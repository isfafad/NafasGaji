import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/currency_formatter.dart';
import '../../../../../domain/models/transaction_model.dart';
import '../../../../../l10n/app_localizations.dart';

/// Compact summary panel docked at the bottom of the Home (Beranda) tab,
/// right above the Bottom Navigation bar.
class StickySummaryBar extends StatelessWidget {
  const StickySummaryBar({
    super.key,
    required this.summary,
  });

  final LedgerSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final financialColors = context.financialColors;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: _SummaryMetric(
              label: l10n.totalCashIn,
              value: CurrencyFormatter.formatRupiah(summary.totalCashIn),
              valueColor: financialColors.cashIn,
            ),
          ),
          _VerticalSeparator(color: theme.colorScheme.outlineVariant),
          Expanded(
            child: _SummaryMetric(
              label: l10n.totalCashOut,
              value: CurrencyFormatter.formatRupiah(summary.totalCashOut),
              valueColor: financialColors.cashOut,
            ),
          ),
          _VerticalSeparator(color: theme.colorScheme.outlineVariant),
          Expanded(
            child: _SummaryMetric(
              label: l10n.balance,
              value: CurrencyFormatter.formatRupiah(summary.balance),
              valueColor: summary.balance >= 0
                  ? financialColors.balancePositive
                  : financialColors.balanceNegative,
              emphasizeLabel: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.valueColor,
    this.emphasizeLabel = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final bool emphasizeLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: emphasizeLabel ? FontWeight.w700 : FontWeight.w500,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _VerticalSeparator extends StatelessWidget {
  const _VerticalSeparator({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      width: 1,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: color,
    );
  }
}
