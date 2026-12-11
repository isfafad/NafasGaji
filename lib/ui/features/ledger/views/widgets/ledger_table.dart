import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/category_localizer.dart';
import '../../../../../core/utils/currency_formatter.dart';
import '../../../../../core/utils/date_formatter.dart';
import '../../../../../domain/models/category_model.dart';
import '../../../../../domain/models/transaction_model.dart';
import '../../../../../l10n/app_localizations.dart';

/// Clean 3-column financial ledger table: `Tanggal | Uang Masuk | Uang Keluar`.
/// Tapping any row opens the detail sheet (with Edit & Delete actions).
class LedgerTable extends StatelessWidget {
  const LedgerTable({
    super.key,
    required this.transactions,
    required this.onTapTransaction,
  });

  final List<TransactionWithCategory> transactions;
  final ValueChanged<TransactionWithCategory> onTapTransaction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final financialColors = context.financialColors;
    final localeCode = Localizations.localeOf(context).languageCode;

    if (transactions.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.receipt_long_outlined,
                  size: 36,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.noTransactionsTitle,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.noTransactionsSubtitle,
                style: TextStyle(
                  fontSize: 12.5,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // 3-Column Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainer,
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 38,
                  child: Text(
                    l10n.date,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(
                  flex: 31,
                  child: Text(
                    l10n.cashIn,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: financialColors.cashIn,
                    ),
                  ),
                ),
                Expanded(
                  flex: 31,
                  child: Text(
                    l10n.cashOut,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: financialColors.cashOut,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Scrollable Transaction Rows
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.zero,
              itemCount: transactions.length,
              separatorBuilder: (_, _) => Divider(
                height: 1,
                thickness: 0.6,
                color: theme.colorScheme.outlineVariant,
              ),
              itemBuilder: (context, index) {
                final item = transactions[index];
                final tx = item.transaction;
                final isCashIn = tx.type == TransactionType.cashIn;
                final formattedDate =
                    DateFormatter.formatShortDate(tx.date, localeCode);
                final formattedAmount =
                    CurrencyFormatter.formatRupiah(tx.amount);
                final categoryName = CategoryLocalizer.displayName(
                  item.category.name,
                  localeCode,
                );
                final subText = tx.notes.isEmpty
                    ? categoryName
                    : '$categoryName • ${tx.notes}';

                return InkWell(
                  onTap: () => onTapTransaction(item),
                  child: Container(
                    color: index.isOdd
                        ? theme.colorScheme.surfaceContainerLow
                            .withValues(alpha: 0.6)
                        : null,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Column 1: Tanggal + Kategori & Catatan
                        Expanded(
                          flex: 38,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                formattedDate,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: Color(item.category.colorValue),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      subText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Column 2: Uang Masuk
                        Expanded(
                          flex: 31,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Text(
                              isCashIn ? formattedAmount : '-',
                              textAlign: TextAlign.right,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: isCashIn
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: isCashIn
                                    ? financialColors.cashIn
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),

                        // Column 3: Uang Keluar
                        Expanded(
                          flex: 31,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Text(
                              !isCashIn ? formattedAmount : '-',
                              textAlign: TextAlign.right,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: !isCashIn
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: !isCashIn
                                    ? financialColors.cashOut
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
