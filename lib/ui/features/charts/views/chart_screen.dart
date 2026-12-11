import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/category_localizer.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/models/category_model.dart';
import '../../../../domain/models/chart_models.dart';
import '../../../../l10n/app_localizations.dart';
import '../../accounts/view_models/accounts_view_model.dart';
import '../../shell/widgets/account_header_pill.dart';
import '../view_models/chart_view_model.dart';

/// Charts tab inside [MainShellScreen]: displays All Time, Weekly, and Monthly
/// analytics (Category Donut Chart + Uang Masuk vs Uang Keluar Bar Chart).
class ChartScreen extends ConsumerWidget {
  const ChartScreen({super.key});

  String _formatPeriodTitle(
    ChartFilterState filter,
    AppLocalizations l10n,
    String localeCode,
  ) {
    switch (filter.period) {
      case ChartPeriod.allTime:
        return l10n.allTime;
      case ChartPeriod.weekly:
        final start = DateFormatter.startOfWeek(filter.anchorDate);
        final end = DateFormatter.endOfWeek(filter.anchorDate);
        return l10n.periodWeekLabel(
          DateFormatter.formatDayMonth(start, localeCode),
          DateFormatter.formatDayMonth(end, localeCode),
        );
      case ChartPeriod.monthly:
        return DateFormatter.formatMonthYear(filter.anchorDate, localeCode);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final financialColors = context.financialColors;

    final activeAccount = ref.watch(activeAccountSummaryProvider)?.account;
    final filter = ref.watch(chartViewModelProvider);
    final vm = ref.read(chartViewModelProvider.notifier);
    final transactionsAsync = ref.watch(chartTransactionsProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 14,
        title: Text(l10n.charts),
        actions: [
          if (activeAccount != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 180),
                child: AccountHeaderPill(account: activeAccount),
              ),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: theme.colorScheme.outlineVariant),
        ),
      ),
      body: activeAccount == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.noAccountsTitle,
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            )
          : transactionsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text(err.toString())),
              data: (transactions) {
                final analytics = ChartViewModel.computeAnalytics(
                  allTransactions: transactions,
                  period: filter.period,
                  anchorDate: filter.anchorDate,
                  localeCode: localeCode,
                  weekLabelBuilder: l10n.weekShort,
                );

                final activeSlices =
                    filter.selectedPieType == TransactionType.cashIn
                        ? analytics.cashInSlices
                        : analytics.cashOutSlices;

                return ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    // 1. Period Switcher: Keseluruhan | Mingguan | Bulanan
                    SegmentedButton<ChartPeriod>(
                      showSelectedIcon: false,
                      style: const ButtonStyle(
                        visualDensity: VisualDensity.compact,
                      ),
                      segments: [
                        ButtonSegment(
                          value: ChartPeriod.allTime,
                          label: Text(
                            l10n.allTime,
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                        ButtonSegment(
                          value: ChartPeriod.weekly,
                          label: Text(
                            l10n.weekly,
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                        ButtonSegment(
                          value: ChartPeriod.monthly,
                          label: Text(
                            l10n.monthly,
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                      ],
                      selected: {filter.period},
                      onSelectionChanged: (sel) {
                        if (sel.isNotEmpty) vm.setPeriod(sel.first);
                      },
                    ),

                    // 2. Period Navigator (Weekly / Monthly)
                    if (filter.period != ChartPeriod.allTime) ...[
                      const SizedBox(height: 8),
                      Card(
                        child: SizedBox(
                          height: 40,
                          child: Row(
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(
                                  Icons.chevron_left_rounded,
                                  size: 20,
                                ),
                                onPressed: vm.previousPeriod,
                              ),
                              Expanded(
                                child: Text(
                                  _formatPeriodTitle(filter, l10n, localeCode),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 20,
                                ),
                                onPressed: vm.nextPeriod,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),

                    // 3. Compact 3-Column Summary Card for Selected Period
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _PeriodSummaryItem(
                                label: l10n.totalCashIn,
                                amount: analytics.totalCashIn,
                                color: financialColors.cashIn,
                              ),
                            ),
                            Container(
                              height: 28,
                              width: 1,
                              color: theme.colorScheme.outlineVariant,
                            ),
                            Expanded(
                              child: _PeriodSummaryItem(
                                label: l10n.totalCashOut,
                                amount: analytics.totalCashOut,
                                color: financialColors.cashOut,
                              ),
                            ),
                            Container(
                              height: 28,
                              width: 1,
                              color: theme.colorScheme.outlineVariant,
                            ),
                            Expanded(
                              child: _PeriodSummaryItem(
                                label: l10n.balance,
                                amount: analytics.balance,
                                color: analytics.balance >= 0
                                    ? financialColors.balancePositive
                                    : financialColors.balanceNegative,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (analytics.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            children: [
                              Icon(
                                Icons.bar_chart_rounded,
                                size: 40,
                                color: theme.colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.5),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                l10n.noChartData,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else ...[
                      // 4. Category Breakdown Donut Chart
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      l10n.byCategory,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  SegmentedButton<TransactionType>(
                                    showSelectedIcon: false,
                                    style: const ButtonStyle(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    segments: [
                                      ButtonSegment(
                                        value: TransactionType.cashOut,
                                        label: Text(
                                          l10n.cashOut,
                                          style: const TextStyle(fontSize: 11.5),
                                        ),
                                      ),
                                      ButtonSegment(
                                        value: TransactionType.cashIn,
                                        label: Text(
                                          l10n.cashIn,
                                          style: const TextStyle(fontSize: 11.5),
                                        ),
                                      ),
                                    ],
                                    selected: {filter.selectedPieType},
                                    onSelectionChanged: (sel) {
                                      if (sel.isNotEmpty) {
                                        vm.setPieType(sel.first);
                                      }
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              if (activeSlices.isEmpty)
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 20),
                                  child: Center(
                                    child: Text(
                                      l10n.noChartData,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                )
                              else ...[
                                SizedBox(
                                  height: 185,
                                  child: PieChart(
                                    PieChartData(
                                      sectionsSpace: 2,
                                      centerSpaceRadius: 42,
                                      sections: activeSlices.map((slice) {
                                        final sliceColor =
                                            Color(slice.category.colorValue);
                                        return PieChartSectionData(
                                          color: sliceColor,
                                          value: slice.totalAmount.toDouble(),
                                          radius: 48,
                                          title: slice.percentage >= 8
                                              ? '${slice.percentage.toStringAsFixed(0)}%'
                                              : '',
                                          titleStyle: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color:
                                                foregroundForColor(sliceColor),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ...activeSlices.map((slice) {
                                  final catName = CategoryLocalizer.displayName(
                                    slice.category.name,
                                    localeCode,
                                  );
                                  final amountStr =
                                      CurrencyFormatter.formatRupiah(
                                    slice.totalAmount,
                                  );
                                  final pctStr =
                                      '${slice.percentage.toStringAsFixed(1)}%';
                                  return Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 10,
                                          height: 10,
                                          decoration: BoxDecoration(
                                            color: Color(
                                              slice.category.colorValue,
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            catName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style:
                                                const TextStyle(fontSize: 12.5),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          amountStr,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        SizedBox(
                                          width: 44,
                                          child: Text(
                                            pctStr,
                                            textAlign: TextAlign.right,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: theme.colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 5. Uang Masuk vs Uang Keluar Grouped Bar Chart
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.cashInVsCashOut,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  _LegendDot(
                                    color: financialColors.cashIn,
                                    label: l10n.cashIn,
                                  ),
                                  const SizedBox(width: 14),
                                  _LegendDot(
                                    color: financialColors.cashOut,
                                    label: l10n.cashOut,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                height: 200,
                                child: _ComparisonBarChart(
                                  bars: analytics.comparisonBars,
                                  cashInColor: financialColors.cashIn,
                                  cashOutColor: financialColors.cashOut,
                                  cashInLabel: l10n.cashIn,
                                  cashOutLabel: l10n.cashOut,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
    );
  }
}

class _PeriodSummaryItem extends StatelessWidget {
  const _PeriodSummaryItem({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final int amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.5,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              CurrencyFormatter.formatRupiah(amount),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ComparisonBarChart extends StatelessWidget {
  const _ComparisonBarChart({
    required this.bars,
    required this.cashInColor,
    required this.cashOutColor,
    required this.cashInLabel,
    required this.cashOutLabel,
  });

  final List<PeriodComparisonBar> bars;
  final Color cashInColor;
  final Color cashOutColor;
  final String cashInLabel;
  final String cashOutLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var maxVal = 0;
    for (final bar in bars) {
      maxVal = math.max(maxVal, math.max(bar.cashIn, bar.cashOut));
    }
    final maxY = maxVal == 0 ? 100.0 : (maxVal * 1.2);

    return BarChart(
      BarChartData(
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
            strokeWidth: 0.8,
          ),
        ),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => theme.colorScheme.inverseSurface,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final seriesName = rodIndex == 0 ? cashInLabel : cashOutLabel;
              final value = rod.toY.round();
              return BarTooltipItem(
                '$seriesName\n${CurrencyFormatter.formatRupiah(value)}',
                TextStyle(
                  color: theme.colorScheme.onInverseSurface,
                  fontWeight: FontWeight.w700,
                  fontSize: 11.5,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget: (value, meta) {
                if (value == 0) {
                  return Text(
                    '0',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  );
                }
                return Text(
                  _compactAmount(value),
                  style: TextStyle(
                    fontSize: 10.5,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= bars.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    bars[idx].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List<BarChartGroupData>.generate(bars.length, (index) {
          final item = bars[index];
          return BarChartGroupData(
            x: index,
            barsSpace: 4,
            barRods: [
              BarChartRodData(
                toY: item.cashIn.toDouble(),
                color: cashInColor,
                width: 9,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(3),
                ),
              ),
              BarChartRodData(
                toY: item.cashOut.toDouble(),
                color: cashOutColor,
                width: 9,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(3),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  String _compactAmount(double value) {
    if (value >= 1000000000) {
      return '${(value / 1000000000).toStringAsFixed(1)}M';
    }
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}jt';
    }
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}rb';
    }
    return value.round().toString();
  }
}
