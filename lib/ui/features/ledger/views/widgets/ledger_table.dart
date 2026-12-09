import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/currency_formatter.dart';
import '../../../../../core/utils/date_formatter.dart';
import '../../../../../domain/models/category_model.dart';
import '../../../../../domain/models/transaction_model.dart';
import '../../../../../l10n/app_localizations.dart';

/// Scrollable financial ledger table with fixed header columns:
/// `Date | Cash In | Cash Out` plus quick edit access on each row.
class LedgerTable extends StatelessWidget {
  const LedgerTable({
    super.key,
    required this.transactions,
    required this.onTapTransaction,
    required this.onEditTransaction,
  });

  final List<TransactionWithCategory> transactions;
  final ValueChanged<TransactionWithCategory> onTapTransaction;
  final ValueChanged<TransactionWithCategory> onEditTransaction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final financialColors = context.financialColors;
    final localeCode = Localizations.localeOf(context).languageCode;

    if (transactions.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 56,
                color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.noTransactionsTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                l10n.noTransactionsSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        // Table Column Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest
                .withValues(alpha: 0.7),
            border: Border(
              top: BorderSide(color: theme.colorScheme.outlineVariant),
              bottom: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 34,
                child: Text(
                  l10n.date,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                flex: 30,
                child: Text(
                  l10n.cashIn,
                  textAlign: TextAlign.right,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: financialColors.cashIn,
                  ),
                ),
              ),
              Expanded(
                flex: 30,
                child: Text(
                  l10n.cashOut,
                  textAlign: TextAlign.right,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: financialColors.cashOut,
                  ),
                ),
              ),
              const SizedBox(width: 48), // space for 48dp edit action button
            ],
          ),
        ),

        // Scrollable Rows
        Expanded(
          child: ListView.separated(
            itemCount: transactions.length,
            separatorBuilder: (_, _) => Divider(
              height: 1,
              thickness: 0.7,
              color: theme.colorScheme.outlineVariant,
            ),
            itemBuilder: (context, index) {
              final item = transactions[index];
              final tx = item.transaction;
              final isCashIn = tx.type == TransactionType.cashIn;
              final formattedDate =
                  DateFormatter.formatShortDate(tx.date, localeCode);
              final formattedAmount = CurrencyFormatter.formatRupiah(tx.amount);

              final baseSemantics = isCashIn
                  ? l10n.semanticsCashInRow(
                      formattedDate,
                      item.category.name,
                      formattedAmount,
                    )
                  : l10n.semanticsCashOutRow(
                      formattedDate,
                      item.category.name,
                      formattedAmount,
                    );
              final semanticsLabel = tx.notes.isNotEmpty
                  ? '$baseSemantics, ${tx.notes}'
                  : baseSemantics;

              return Container(
                color: index.isOdd
                    ? theme.colorScheme.surfaceContainerLowest
                        .withValues(alpha: 0.5)
                    : null,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Semantics(
                        button: true,
                        excludeSemantics: true,
                        label: semanticsLabel,
                        child: InkWell(
                          onTap: () => onTapTransaction(item),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Date + Category + Notes preview
                                Expanded(
                                  flex: 34,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        formattedDate,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Row(
                                        children: [
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: Color(
                                                  item.category.colorValue),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 5),
                                          Expanded(
                                            child: Text(
                                              item.category.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                color: theme.colorScheme
                                                    .onSurfaceVariant,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (tx.notes.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          tx.notes,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),

                                // Cash In column
                                Expanded(
                                  flex: 30,
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 4),
                                    child: Text(
                                      isCashIn ? formattedAmount : '-',
                                      textAlign: TextAlign.right,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: isCashIn
                                            ? FontWeight.w700
                                            : FontWeight.normal,
                                        color: isCashIn
                                            ? financialColors.cashIn
                                            : theme
                                                .colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ),

                                // Cash Out column
                                Expanded(
                                  flex: 30,
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 4),
                                    child: Text(
                                      !isCashIn ? formattedAmount : '-',
                                      textAlign: TextAlign.right,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: !isCashIn
                                            ? FontWeight.w700
                                            : FontWeight.normal,
                                        color: !isCashIn
                                            ? financialColors.cashOut
                                            : theme
                                                .colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Accessible 48x48dp Quick Edit button sibling
                    IconButton(
                      tooltip:
                          '${l10n.editTransaction} (${item.category.name}, $formattedDate)',
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 20,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      onPressed: () => onEditTransaction(item),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
