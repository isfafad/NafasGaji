import 'category_model.dart';

/// Time-range filter modes for the Charts screen.
enum ChartPeriod {
  allTime,
  weekly,
  monthly,
}

/// A single category slice for the Donut/Pie chart.
class CategorySlice {
  const CategorySlice({
    required this.category,
    required this.totalAmount,
    required this.percentage,
  });

  final CategoryModel category;
  final int totalAmount;
  final double percentage;
}

/// A single bar bucket comparing Cash In vs Cash Out.
class PeriodComparisonBar {
  const PeriodComparisonBar({
    required this.label,
    required this.cashIn,
    required this.cashOut,
  });

  final String label;
  final int cashIn;
  final int cashOut;
}

/// Aggregated chart dataset for a selected account & period.
class ChartAnalytics {
  const ChartAnalytics({
    required this.totalCashIn,
    required this.totalCashOut,
    required this.cashInSlices,
    required this.cashOutSlices,
    required this.comparisonBars,
    required this.transactionCount,
  });

  static const empty = ChartAnalytics(
    totalCashIn: 0,
    totalCashOut: 0,
    cashInSlices: [],
    cashOutSlices: [],
    comparisonBars: [],
    transactionCount: 0,
  );

  final int totalCashIn;
  final int totalCashOut;
  final List<CategorySlice> cashInSlices;
  final List<CategorySlice> cashOutSlices;
  final List<PeriodComparisonBar> comparisonBars;
  final int transactionCount;

  int get balance => totalCashIn - totalCashOut;
  bool get isEmpty => transactionCount == 0;
}
