import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/local/app_database.dart';
import '../../data/repositories/drift_account_repository.dart';
import '../../data/repositories/drift_category_repository.dart';
import '../../data/repositories/drift_transaction_repository.dart';
import '../../data/services/pdf_export_service.dart';
import '../../data/services/preferences_service.dart';
import '../../domain/repositories/account_repository.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/repositories/transaction_repository.dart';

/// Overridden in `main.dart` with the initialized [SharedPreferences] instance.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  return PreferencesService(ref.watch(sharedPreferencesProvider));
});

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return DriftCategoryRepository(db: ref.watch(appDatabaseProvider));
});

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return DriftAccountRepository(
    db: ref.watch(appDatabaseProvider),
    categoryRepository: ref.watch(categoryRepositoryProvider),
  );
});

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return DriftTransactionRepository(db: ref.watch(appDatabaseProvider));
});

final pdfExportServiceProvider = Provider<PdfExportService>((ref) {
  return PdfExportService();
});
