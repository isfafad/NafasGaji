import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/currency_formatter.dart';
import '../../../../../domain/models/transaction_model.dart';
import '../../../../../l10n/app_localizations.dart';

/// Sticky footer pinned at the very bottom of the Ledger screen showing
/// Total Cash In, Total Cash Out, and Balance.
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

    final cashInText = CurrencyFormatter.formatRupiah(summary.totalCashIn);
    final cashOutText = CurrencyFormatter.formatRupiah(summary.totalCashOut);
    final balanceText = CurrencyFormatter.formatRupiah(summary.balance);

    return Material(
      elevation: 8,
      color: theme.colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: theme.colorScheme.outlineVariant, width: 1),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: _SummaryCell(
                  label: l10n.totalCashIn,
                  value: cashInText,
                  valueColor: financialColors.cashIn,
                  icon: Icons.arrow_downward_rounded,
                ),
              ),
              _VerticalDivider(color: theme.colorScheme.outlineVariant),
              Expanded(
                child: _SummaryCell(
                  label: l10n.totalCashOut,
                  value: cashOutText,
                  valueColor: financialColors.cashOut,
                  icon: Icons.arrow_upward_rounded,
                ),
              ),
              _VerticalDivider(color: theme.colorScheme.outlineVariant),
              Expanded(
                child: _SummaryCell(
                  label: l10n.balance,
                  value: balanceText,
                  valueColor: summary.balance >= 0
                      ? financialColors.balancePositive
                      : financialColors.balanceNegative,
                  icon: Icons.account_balance_wallet_outlined,
                  isHighlighted: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCell extends StatelessWidget {
  const _SummaryCell({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.icon,
    this.isHighlighted = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final IconData icon;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '$label: $value',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: valueColor),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight:
                        isHighlighted ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: theme.textTheme.titleSmall?.copyWith(
                color: valueColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      width: 1,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: color,
    );
  }
}
