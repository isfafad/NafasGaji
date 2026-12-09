import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/models/category_model.dart';
import '../../../../domain/models/chart_models.dart';
import '../../../../domain/models/transaction_model.dart';
import '../../ledger/view_models/ledger_view_model.dart';

/// Immutable filter state for the Charts screen.
class ChartFilterState {
  const ChartFilterState({
    required this.period,
    required this.anchorDate,
    required this.selectedPieType,
  });

  final ChartPeriod period;
  final DateTime anchorDate;
  final TransactionType selectedPieType;

  ChartFilterState copyWith({
    ChartPeriod? period,
    DateTime? anchorDate,
    TransactionType? selectedPieType,
  }) {
    return ChartFilterState(
      period: period ?? this.period,
      anchorDate: anchorDate ?? this.anchorDate,
      selectedPieType: selectedPieType ?? this.selectedPieType,
    );
  }
}

/// ViewModel managing chart time-period selection, navigation, and aggregation.
class ChartViewModel extends Notifier<ChartFilterState> {
  @override
  ChartFilterState build() {
    return ChartFilterState(
      period: ChartPeriod.monthly,
      anchorDate: DateFormatter.dateOnly(DateTime.now()),
      selectedPieType: TransactionType.cashOut,
    );
  }

  void setPeriod(ChartPeriod period) {
    state = state.copyWith(period: period);
  }

  void setPieType(TransactionType type) {
    state = state.copyWith(selectedPieType: type);
  }

  void previousPeriod() {
    switch (state.period) {
      case ChartPeriod.allTime:
        return;
      case ChartPeriod.weekly:
        state = state.copyWith(
          anchorDate: state.anchorDate.subtract(const Duration(days: 7)),
        );
      case ChartPeriod.monthly:
        state = state.copyWith(
          anchorDate: DateTime(state.anchorDate.year, state.anchorDate.month - 1, 1),
        );
    }
  }

  void nextPeriod() {
    switch (state.period) {
      case ChartPeriod.allTime:
        return;
      case ChartPeriod.weekly:
        state = state.copyWith(
          anchorDate: state.anchorDate.add(const Duration(days: 7)),
        );
      case ChartPeriod.monthly:
        state = state.copyWith(
          anchorDate: DateTime(state.anchorDate.year, state.anchorDate.month + 1, 1),
        );
    }
  }

  /// Pure aggregation helper (also directly unit-testable).
  static ChartAnalytics computeAnalytics({
    required List<TransactionWithCategory> allTransactions,
    required ChartPeriod period,
    required DateTime anchorDate,
    required String localeCode,
    required String Function(int weekIndex) weekLabelBuilder,
  }) {
    final filtered = _filterByPeriod(
      allTransactions,
      period: period,
      anchorDate: anchorDate,
    );

    if (filtered.isEmpty) {
      return ChartAnalytics.empty;
    }

    var totalIn = 0;
    var totalOut = 0;
    final inByCategory = <int, (CategoryModel, int)>{};
    final outByCategory = <int, (CategoryModel, int)>{};

    for (final item in filtered) {
      final tx = item.transaction;
      final cat = item.category;
      if (tx.type == TransactionType.cashIn) {
        totalIn += tx.amount;
        final current = inByCategory[cat.id];
        inByCategory[cat.id] = (cat, (current?.$2 ?? 0) + tx.amount);
      } else {
        totalOut += tx.amount;
        final current = outByCategory[cat.id];
        outByCategory[cat.id] = (cat, (current?.$2 ?? 0) + tx.amount);
      }
    }

    final cashInSlices = _buildSlices(inByCategory.values, totalIn);
    final cashOutSlices = _buildSlices(outByCategory.values, totalOut);
    final comparisonBars = _buildComparisonBars(
      filtered: filtered,
      period: period,
      anchorDate: anchorDate,
      localeCode: localeCode,
      weekLabelBuilder: weekLabelBuilder,
    );

    return ChartAnalytics(
      totalCashIn: totalIn,
      totalCashOut: totalOut,
      cashInSlices: cashInSlices,
      cashOutSlices: cashOutSlices,
      comparisonBars: comparisonBars,
      transactionCount: filtered.length,
    );
  }

  static List<TransactionWithCategory> _filterByPeriod(
    List<TransactionWithCategory> items, {
    required ChartPeriod period,
    required DateTime anchorDate,
  }) {
    switch (period) {
      case ChartPeriod.allTime:
        return items;
      case ChartPeriod.weekly:
        final start = DateFormatter.startOfWeek(anchorDate);
        final end = DateFormatter.endOfWeek(anchorDate);
        return items
            .where(
              (item) =>
                  !item.transaction.date.isBefore(start) &&
                  !item.transaction.date.isAfter(end),
            )
            .toList();
      case ChartPeriod.monthly:
        final start = DateFormatter.startOfMonth(anchorDate);
        final end = DateFormatter.endOfMonth(anchorDate);
        return items
            .where(
              (item) =>
                  !item.transaction.date.isBefore(start) &&
                  !item.transaction.date.isAfter(end),
            )
            .toList();
    }
  }

  static List<CategorySlice> _buildSlices(
    Iterable<(CategoryModel, int)> entries,
    int grandTotal,
  ) {
    if (grandTotal <= 0) return const <CategorySlice>[];
    final list = entries
        .map(
          (entry) => CategorySlice(
            category: entry.$1,
            totalAmount: entry.$2,
            percentage: (entry.$2 / grandTotal) * 100.0,
          ),
        )
        .toList()
      ..sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
    return list;
  }

  static List<PeriodComparisonBar> _buildComparisonBars({
    required List<TransactionWithCategory> filtered,
    required ChartPeriod period,
    required DateTime anchorDate,
    required String localeCode,
    required String Function(int weekIndex) weekLabelBuilder,
  }) {
    switch (period) {
      case ChartPeriod.weekly:
        final weekStart = DateFormatter.startOfWeek(anchorDate);
        final inTotals = List<int>.filled(7, 0);
        final outTotals = List<int>.filled(7, 0);
        for (final item in filtered) {
          final dayIndex = item.transaction.date.weekday - 1;
          if (dayIndex >= 0 && dayIndex < 7) {
            if (item.transaction.type == TransactionType.cashIn) {
              inTotals[dayIndex] += item.transaction.amount;
            } else {
              outTotals[dayIndex] += item.transaction.amount;
            }
          }
        }
        return List<PeriodComparisonBar>.generate(7, (i) {
          final day = weekStart.add(Duration(days: i));
          return PeriodComparisonBar(
            label: DateFormatter.formatDayShort(day, localeCode),
            cashIn: inTotals[i],
            cashOut: outTotals[i],
          );
        });

      case ChartPeriod.monthly:
        final daysInMonth =
            DateTime(anchorDate.year, anchorDate.month + 1, 0).day;
        final weekCount = ((daysInMonth - 1) ~/ 7) + 1;
        final inTotals = List<int>.filled(weekCount, 0);
        final outTotals = List<int>.filled(weekCount, 0);
        for (final item in filtered) {
          final bucket = (item.transaction.date.day - 1) ~/ 7;
          if (bucket >= 0 && bucket < weekCount) {
            if (item.transaction.type == TransactionType.cashIn) {
              inTotals[bucket] += item.transaction.amount;
            } else {
              outTotals[bucket] += item.transaction.amount;
            }
          }
        }
        return List<PeriodComparisonBar>.generate(
          weekCount,
          (i) => PeriodComparisonBar(
            label: weekLabelBuilder(i + 1),
            cashIn: inTotals[i],
            cashOut: outTotals[i],
          ),
        );

      case ChartPeriod.allTime:
        final buckets = <DateTime, (int, int)>{};
        for (final item in filtered) {
          final monthKey =
              DateTime(item.transaction.date.year, item.transaction.date.month);
          final current = buckets[monthKey] ?? (0, 0);
          if (item.transaction.type == TransactionType.cashIn) {
            buckets[monthKey] = (current.$1 + item.transaction.amount, current.$2);
          } else {
            buckets[monthKey] = (current.$1, current.$2 + item.transaction.amount);
          }
        }
        final sortedKeys = buckets.keys.toList()..sort();
        // Keep up to the most recent 6 months so bars remain readable on mobile.
        final visibleKeys = sortedKeys.length > 6
            ? sortedKeys.sublist(sortedKeys.length - 6)
            : sortedKeys;
        return visibleKeys.map((monthKey) {
          final totals = buckets[monthKey]!;
          return PeriodComparisonBar(
            label: DateFormatter.formatShortMonthYear(monthKey, localeCode),
            cashIn: totals.$1,
            cashOut: totals.$2,
          );
        }).toList();
    }
  }
}

final chartViewModelProvider =
    NotifierProvider<ChartViewModel, ChartFilterState>(
  ChartViewModel.new,
);

/// Convenience provider exposing active account transactions for the chart view.
final chartTransactionsProvider = activeAccountTransactionsProvider;
