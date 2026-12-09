import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../../data/services/pdf_export_service.dart';
import '../../../../domain/models/account_model.dart';

/// Export scope options presented to the user before generating a PDF.
enum PdfExportScope {
  allTime,
  monthly,
  customRange,
}

/// ViewModel orchestrating PDF report generation and manual folder saving.
class PdfExportViewModel extends Notifier<bool> {
  @override
  bool build() => false; // isExporting

  /// Generates a PDF for [account] and asks the user to choose a destination
  /// folder manually. Returns saved path/URI or `null` if cancelled.
  Future<String?> exportAndSaveToFolder({
    required AccountModel account,
    required String localeCode,
    required PdfReportLabels labels,
    required String periodDescription,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    state = true;
    try {
      final transactions =
          await ref.read(transactionRepositoryProvider).getTransactionsForAccount(
                account.id,
                startDate: startDate,
                endDate: endDate,
              );

      final pdfService = ref.read(pdfExportServiceProvider);
      final bytes = await pdfService.buildReportPdf(
        account: account,
        transactions: transactions,
        periodDescription: periodDescription,
        localeCode: localeCode,
        labels: labels,
      );

      final fileName = pdfService.buildSuggestedFileName(account.name);
      return await pdfService.savePdfToFolder(
        pdfBytes: bytes,
        suggestedFileName: fileName,
      );
    } finally {
      state = false;
    }
  }

  /// Generates a PDF for [account] and opens the system preview/print dialog.
  Future<void> previewAndPrint({
    required AccountModel account,
    required String localeCode,
    required PdfReportLabels labels,
    required String periodDescription,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    state = true;
    try {
      final transactions =
          await ref.read(transactionRepositoryProvider).getTransactionsForAccount(
                account.id,
                startDate: startDate,
                endDate: endDate,
              );

      final pdfService = ref.read(pdfExportServiceProvider);
      final bytes = await pdfService.buildReportPdf(
        account: account,
        transactions: transactions,
        periodDescription: periodDescription,
        localeCode: localeCode,
        labels: labels,
      );

      final fileName = pdfService.buildSuggestedFileName(account.name);
      await pdfService.previewAndPrintPdf(
        pdfBytes: bytes,
        fileName: fileName,
      );
    } finally {
      state = false;
    }
  }
}

final pdfExportViewModelProvider = NotifierProvider<PdfExportViewModel, bool>(
  PdfExportViewModel.new,
);
