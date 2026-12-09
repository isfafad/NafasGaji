import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/models/category_model.dart';
import '../../../../domain/models/chart_models.dart';
import '../../../../l10n/app_localizations.dart';
import '../../accounts/view_models/accounts_view_model.dart';
import '../../accounts/views/account_selector_sheet.dart';
import '../view_models/chart_view_model.dart';

/// Analytics screen for the currently selected account with All Time, Weekly,
/// and Monthly views (Category Donut Chart + Cash In vs Cash Out Bar Chart).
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.charts,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (activeAccount != null)
              Text(
                activeAccount.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          if (activeAccount != null)
            IconButton(
              tooltip: l10n.selectAccount,
              icon: const Icon(Icons.swap_horiz_rounded),
              onPressed: () {
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  showDragHandle: true,
                  builder: (_) => const AccountSelectorSheet(),
                );
              },
            ),
        ],
      ),
      body: transactionsAsync.when(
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
            padding: const EdgeInsets.all(16),
            children: [
              // 1. Period Switcher: All Time | Weekly | Monthly
              SegmentedButton<ChartPeriod>(
                segments: [
                  ButtonSegment(
                    value: ChartPeriod.allTime,
                    label: Text(l10n.allTime),
                  ),
                  ButtonSegment(
                    value: ChartPeriod.weekly,
                    label: Text(l10n.weekly),
                  ),
                  ButtonSegment(
                    value: ChartPeriod.monthly,
                    label: Text(l10n.monthly),
                  ),
                ],
                selected: {filter.period},
                onSelectionChanged: (sel) {
                  if (sel.isNotEmpty) vm.setPeriod(sel.first);
                },
              ),

              // 2. Period Navigator (Weekly / Monthly)
              if (filter.period != ChartPeriod.allTime) ...[
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          tooltip: l10n.semanticsPreviousPeriod,
                          icon: const Icon(Icons.chevron_left),
                          onPressed: vm.previousPeriod,
                        ),
                        Expanded(
                          child: Text(
                            _formatPeriodTitle(filter, l10n, localeCode),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.semanticsNextPeriod,
                          icon: const Icon(Icons.chevron_right),
                          onPressed: vm.nextPeriod,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),

              // 3. Summary Metrics for Selected Period
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      label: l10n.totalCashIn,
                      amount: analytics.totalCashIn,
                      color: financialColors.cashIn,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MetricCard(
                      label: l10n.totalCashOut,
                      amount: analytics.totalCashOut,
                      color: financialColors.cashOut,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _MetricCard(
                label: l10n.balance,
                amount: analytics.balance,
                color: analytics.balance >= 0
                    ? financialColors.balancePositive
                    : financialColors.balanceNegative,
              ),
              const SizedBox(height: 16),

              if (analytics.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(
                          Icons.bar_chart_rounded,
                          size: 48,
                          color: theme.colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.noChartData,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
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
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                l10n.byCategory,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            SegmentedButton<TransactionType>(
                              showSelectedIcon: false,
                              segments: [
                                ButtonSegment(
                                  value: TransactionType.cashOut,
                                  label: Text(l10n.cashOut),
                                ),
                                ButtonSegment(
                                  value: TransactionType.cashIn,
                                  label: Text(l10n.cashIn),
                                ),
                              ],
                              selected: {filter.selectedPieType},
                              onSelectionChanged: (sel) {
                                if (sel.isNotEmpty) vm.setPieType(sel.first);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (activeSlices.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: Text(
                                l10n.noChartData,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          )
                        else ...[
                          SizedBox(
                            height: 210,
                            child: ExcludeSemantics(
                              child: PieChart(
                                PieChartData(
                                  sectionsSpace: 2,
                                  centerSpaceRadius: 46,
                                  sections: activeSlices.map((slice) {
                                    final sliceColor =
                                        Color(slice.category.colorValue);
                                    return PieChartSectionData(
                                      color: sliceColor,
                                      value: slice.totalAmount.toDouble(),
                                      radius: 54,
                                      title: slice.percentage >= 8
                                          ? '${slice.percentage.toStringAsFixed(0)}%'
                                          : '',
                                      titleStyle: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: foregroundForColor(sliceColor),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ...activeSlices.map((slice) {
                            final amountStr = CurrencyFormatter.formatRupiah(
                              slice.totalAmount,
                            );
                            final pctStr =
                                '${slice.percentage.toStringAsFixed(1)}%';
                            return Semantics(
                              excludeSemantics: true,
                              label:
                                  '${slice.category.name}: $amountStr ($pctStr)',
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 5),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: Color(slice.category.colorValue),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        slice.category.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        '$amountStr ($pctStr)',
                                        textAlign: TextAlign.right,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 5. Cash In vs Cash Out Grouped Bar Chart
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.cashInVsCashOut,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 16,
                          runSpacing: 8,
                          children: [
                            _LegendChip(
                              color: financialColors.cashIn,
                              icon: Icons.arrow_downward_rounded,
                              label: l10n.cashIn,
                            ),
                            _LegendChip(
                              color: financialColors.cashOut,
                              icon: Icons.arrow_upward_rounded,
                              label: l10n.cashOut,
                              outlined: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 230,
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

class _MetricCard extends StatelessWidget {
  const _MetricCard({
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
    final formatted = CurrencyFormatter.formatRupiah(amount);
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '$label: $formatted',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  formatted,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.color,
    required this.icon,
    required this.label,
    this.outlined = false,
  });

  final Color color;
  final IconData icon;
  final String label;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: outlined ? color.withValues(alpha: 0.25) : color,
            border: outlined ? Border.all(color: color, width: 2) : null,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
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

    final semanticsSummary = bars
        .where((b) => b.cashIn > 0 || b.cashOut > 0)
        .map(
          (b) =>
              '${b.label}: $cashInLabel ${CurrencyFormatter.formatRupiah(b.cashIn)}, '
              '$cashOutLabel ${CurrencyFormatter.formatRupiah(b.cashOut)}',
        )
        .join('. ');

    return Semantics(
      label: semanticsSummary.isEmpty
          ? '$cashInLabel vs $cashOutLabel'
          : semanticsSummary,
      excludeSemantics: true,
      child: BarChart(
        BarChartData(
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => FlLine(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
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
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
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
                reservedSize: 52,
                getTitlesWidget: (value, meta) {
                  if (value == 0) {
                    return Text('0', style: theme.textTheme.labelSmall);
                  }
                  return Text(
                    _compactAmount(value),
                    style: theme.textTheme.labelSmall,
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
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
                      style: theme.textTheme.labelSmall,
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
                  width: 10,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
                BarChartRodData(
                  toY: item.cashOut.toDouble(),
                  color: cashOutColor.withValues(alpha: 0.72),
                  borderSide: BorderSide(color: cashOutColor, width: 1.5),
                  width: 10,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            );
          }),
        ),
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
