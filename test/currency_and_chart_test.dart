import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:nafas_gaji/core/utils/currency_formatter.dart';
import 'package:nafas_gaji/domain/models/category_model.dart';
import 'package:nafas_gaji/domain/models/chart_models.dart';
import 'package:nafas_gaji/domain/models/transaction_model.dart';
import 'package:nafas_gaji/ui/features/charts/view_models/chart_view_model.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
    await initializeDateFormatting('en');
  });

  group('CurrencyFormatter', () {
    test('formats positive whole Rupiah with dot separators', () {
      expect(CurrencyFormatter.formatRupiah(0), 'Rp.0');
      expect(CurrencyFormatter.formatRupiah(500), 'Rp.500');
      expect(CurrencyFormatter.formatRupiah(50000), 'Rp.50.000');
      expect(CurrencyFormatter.formatRupiah(2474722), 'Rp.2.474.722');
      expect(CurrencyFormatter.formatRupiah(1500000000), 'Rp.1.500.000.000');
    });

    test('formats negative Rupiah balance cleanly', () {
      expect(CurrencyFormatter.formatRupiah(-125000), '-Rp.125.000');
    });

    test('parses formatted strings back to integer', () {
      expect(CurrencyFormatter.parseRupiah('Rp.2.474.722'), 2474722);
      expect(CurrencyFormatter.parseRupiah('2.474.722'), 2474722);
      expect(CurrencyFormatter.parseRupiah(''), isNull);
    });

    test('RupiahInputFormatter inserts thousand separators live', () {
      const formatter = RupiahInputFormatter();
      final result = formatter.formatEditUpdate(
        const TextEditingValue(text: '247472'),
        const TextEditingValue(text: '2474722'),
      );
      expect(result.text, '2.474.722');
    });
  });

  group('ChartViewModel.computeAnalytics', () {
    final now = DateTime(2026, 12, 9);
    final salaryCat = CategoryModel(
      id: 1,
      uuid: 'c-1',
      name: 'Gaji',
      type: TransactionType.cashIn,
      colorValue: 0xFF1B8A5A,
      isSystemFallback: false,
      createdAt: now,
      updatedAt: now,
    );
    final foodCat = CategoryModel(
      id: 2,
      uuid: 'c-2',
      name: 'Makan',
      type: TransactionType.cashOut,
      colorValue: 0xFFE53935,
      isSystemFallback: false,
      createdAt: now,
      updatedAt: now,
    );
    final transportCat = CategoryModel(
      id: 3,
      uuid: 'c-3',
      name: 'Transportasi',
      type: TransactionType.cashOut,
      colorValue: 0xFFFB8C00,
      isSystemFallback: false,
      createdAt: now,
      updatedAt: now,
    );

    TransactionWithCategory makeTx({
      required int id,
      required CategoryModel cat,
      required int amount,
      required DateTime date,
    }) {
      return TransactionWithCategory(
        transaction: TransactionModel(
          id: id,
          uuid: 'tx-$id',
          accountId: 1,
          categoryId: cat.id,
          type: cat.type,
          amount: amount,
          date: date,
          notes: '',
          createdAt: date,
          updatedAt: date,
        ),
        category: cat,
      );
    }

    final sampleTxs = [
      // December 2026 (same week as Wed 2026-12-09)
      makeTx(id: 1, cat: salaryCat, amount: 2474722, date: DateTime(2026, 12, 7)),
      makeTx(id: 2, cat: foodCat, amount: 75000, date: DateTime(2026, 12, 9)),
      makeTx(
        id: 3,
        cat: transportCat,
        amount: 25000,
        date: DateTime(2026, 12, 9),
      ),
      // Earlier in December 2026 (outside Dec 7-13 week)
      makeTx(id: 4, cat: foodCat, amount: 50000, date: DateTime(2026, 12, 1)),
      // Previous month (November 2026)
      makeTx(id: 5, cat: salaryCat, amount: 1000000, date: DateTime(2026, 11, 25)),
    ];

    test('computes All Time totals, slices, and monthly comparison bars', () {
      final analytics = ChartViewModel.computeAnalytics(
        allTransactions: sampleTxs,
        period: ChartPeriod.allTime,
        anchorDate: now,
        localeCode: 'id',
        weekLabelBuilder: (n) => 'M$n',
      );

      expect(analytics.totalCashIn, 3474722);
      expect(analytics.totalCashOut, 150000);
      expect(analytics.balance, 3324722);
      expect(analytics.cashOutSlices.length, 2);
      expect(analytics.cashOutSlices.first.category.name, 'Makan');
      expect(analytics.cashOutSlices.first.totalAmount, 125000);
      expect(analytics.comparisonBars.length, 2); // Nov & Dec
    });

    test('computes Monthly totals excluding other months', () {
      final analytics = ChartViewModel.computeAnalytics(
        allTransactions: sampleTxs,
        period: ChartPeriod.monthly,
        anchorDate: now,
        localeCode: 'id',
        weekLabelBuilder: (n) => 'M$n',
      );

      expect(analytics.totalCashIn, 2474722);
      expect(analytics.totalCashOut, 150000);
      expect(analytics.balance, 2324722);
      expect(analytics.comparisonBars.length, 5); // 31 days -> 5 week buckets
    });

    test('computes Weekly totals strictly within Mon-Sun week', () {
      final analytics = ChartViewModel.computeAnalytics(
        allTransactions: sampleTxs,
        period: ChartPeriod.weekly,
        anchorDate: now,
        localeCode: 'id',
        weekLabelBuilder: (n) => 'M$n',
      );

      expect(analytics.totalCashIn, 2474722);
      expect(analytics.totalCashOut, 100000);
      expect(analytics.balance, 2374722);
      expect(analytics.comparisonBars.length, 7); // 7 days Mon-Sun
    });
  });
}
