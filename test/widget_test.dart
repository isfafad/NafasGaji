import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:nafas_gaji/app.dart';
import 'package:nafas_gaji/core/providers/app_providers.dart';
import 'package:nafas_gaji/data/local/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
    await initializeDateFormatting('en');
  });

  testWidgets(
      'NafasGaji defaults to Indonesian, creates account with initial balance, and switches language & theme',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final testDb = AppDatabase(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(testDb),
        ],
        child: const NafasGajiApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Default Indonesian empty state
    expect(find.text('Belum Ada Akun Keuangan'), findsOneWidget);
    expect(find.text('Buat Akun Pertama'), findsOneWidget);

    // Create first account with optional initial balance Rp.2.474.722
    await tester.tap(find.text('Buat Akun Pertama'));
    await tester.pumpAndSettle();

    final textFields = find.byType(TextFormField);
    await tester.enterText(textFields.at(0), 'Gaji Bulanan');
    await tester.enterText(textFields.at(1), '2474722');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    // Account active & initial balance appears as Cash In + Total Cash In + Balance
    expect(find.text('Gaji Bulanan'), findsOneWidget);
    expect(find.text('Rp.2.474.722'), findsAtLeastNWidgets(2));
    expect(find.text('Total Cash In'), findsOneWidget);
    expect(find.text('Total Cash Out'), findsOneWidget);
    expect(find.text('Saldo'), findsOneWidget);

    // Verify accessibility guidelines (Android 48dp tap targets & semantic labels)
    final semanticsHandle = tester.ensureSemantics();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semanticsHandle.dispose();

    // Open Settings -> Switch to English and enable Dark Mode
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Pengaturan'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);

    // Toggle Dark Mode switch
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Dark Mode'), findsOneWidget);

    // Navigate back to Ledger and verify English labels & contrast in Dark Mode
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Balance'), findsOneWidget);

    final darkSemantics = tester.ensureSemantics();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    darkSemantics.dispose();

    // Cleanly unmount Riverpod streams and flush Drift's zero-duration cleanup timer.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await tester.runAsync(() => testDb.close());
  });
}
