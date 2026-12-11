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
      'NafasGaji renders Bottom Navigation in Indonesian, creates account, adds transaction, and switches to English & Dark Mode',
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

    // 1. Verify Bottom Navigation tabs & default Indonesian empty state
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Grafik'), findsOneWidget);
    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Belum Ada Akun Keuangan'), findsOneWidget);

    // 2. Create first account with optional initial balance Rp.2.474.722
    await tester.tap(find.text('Buat Akun Pertama'));
    await tester.pumpAndSettle();

    final dialogFields = find.byType(TextFormField);
    await tester.enterText(dialogFields.at(0), 'Gaji Bulanan');
    await tester.enterText(dialogFields.at(1), '2474722');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    // 3. Verify natural Indonesian labels on Home (Uang Masuk, Uang Keluar, Total Uang Masuk, Total Uang Keluar, Saldo)
    expect(find.text('Gaji Bulanan'), findsAtLeastNWidgets(1));
    expect(find.text('Uang Masuk'), findsAtLeastNWidgets(2));
    expect(find.text('Uang Keluar'), findsAtLeastNWidgets(2));
    expect(find.text('Total Uang Masuk'), findsOneWidget);
    expect(find.text('Total Uang Keluar'), findsOneWidget);
    expect(find.text('Saldo'), findsOneWidget);
    expect(find.text('Rp.2.474.722'), findsAtLeastNWidgets(2));

    // 4. Open compact Add Transaction (Uang Keluar) and save & exit
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Tambah Transaksi'), findsOneWidget);
    expect(find.text('Simpan & Lanjut'), findsOneWidget);
    expect(find.text('Simpan & Keluar'), findsOneWidget);

    final formFields = find.byType(TextFormField);
    await tester.enterText(formFields.at(0), '45000');
    await tester.enterText(formFields.at(1), 'Makan siang');
    await tester.tap(find.text('Simpan & Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Rp.45.000'), findsAtLeastNWidgets(2));
    expect(find.text('Rp.2.429.722'), findsOneWidget);

    // 5. Switch to Pengaturan tab via Bottom Navigation -> verify no accessibility card, switch language to English & toggle Dark Mode
    await tester.tap(find.text('Pengaturan'));
    await tester.pumpAndSettle();

    expect(find.text('Bahasa Aplikasi'), findsOneWidget);
    expect(find.textContaining('TalkBack'), findsNothing);

    await tester.tap(find.text('Bahasa Inggris'));
    await tester.pumpAndSettle();

    expect(find.text('App Language'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Charts'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);

    // Toggle Dark Mode
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Dark Mode'), findsOneWidget);

    // Switch back to Home tab via Bottom Navigation and verify English labels
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Total Cash In'), findsOneWidget);
    expect(find.text('Total Cash Out'), findsOneWidget);
    expect(find.text('Balance'), findsOneWidget);

    // Cleanly unmount Riverpod streams and flush Drift's zero-duration cleanup timer.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await tester.runAsync(() => testDb.close());
  });
}
