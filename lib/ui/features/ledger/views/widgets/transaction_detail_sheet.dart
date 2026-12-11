import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/category_localizer.dart';
import '../../../../../core/utils/currency_formatter.dart';
import '../../../../../core/utils/date_formatter.dart';
import '../../../../../domain/models/category_model.dart';
import '../../../../../domain/models/transaction_model.dart';
import '../../../../../l10n/app_localizations.dart';

/// Compact bottom sheet displaying transaction details with Edit (Ubah) & Delete (Hapus).
class TransactionDetailSheet extends StatelessWidget {
  const TransactionDetailSheet({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final TransactionWithCategory item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final financialColors = context.financialColors;

    final tx = item.transaction;
    final isCashIn = tx.type == TransactionType.cashIn;
    final accentColor =
        isCashIn ? financialColors.cashIn : financialColors.cashOut;
    final badgeBg = isCashIn
        ? financialColors.cashInContainer
        : financialColors.cashOutContainer;
    final onBadge = isCashIn
        ? financialColors.onCashInContainer
        : financialColors.onCashOutContainer;
    final categoryName =
        CategoryLocalizer.displayName(item.category.name, localeCode);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.transactionDetail,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isCashIn ? l10n.cashIn : l10n.cashOut,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: onBadge,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${isCashIn ? '+' : '-'} ${CurrencyFormatter.formatRupiah(tx.amount)}',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: accentColor,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: l10n.date,
                    value: DateFormatter.formatFullDate(tx.date, localeCode),
                  ),
                  Divider(
                    height: 16,
                    color: theme.colorScheme.outlineVariant,
                  ),
                  _DetailRow(
                    icon: Icons.label_outline_rounded,
                    label: l10n.category,
                    value: categoryName,
                    colorDot: Color(item.category.colorValue),
                  ),
                  Divider(
                    height: 16,
                    color: theme.colorScheme.outlineVariant,
                  ),
                  _DetailRow(
                    icon: Icons.notes_rounded,
                    label: l10n.notes,
                    value: tx.notes.isEmpty ? l10n.noNotes : tx.notes,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      side: BorderSide(
                        color: theme.colorScheme.error.withValues(alpha: 0.6),
                      ),
                    ),
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text(l10n.delete),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(l10n.edit),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.colorDot,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? colorDot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 10),
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Row(
            children: [
              if (colorDot != null) ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: colorDot,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
