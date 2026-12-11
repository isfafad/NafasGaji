import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../core/utils/category_localizer.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../domain/models/account_model.dart';
import '../../domain/models/category_model.dart';
import '../../domain/models/transaction_model.dart';

/// Localized labels passed into the PDF generator so exported reports match the
/// active app language (Indonesian or English).
class PdfReportLabels {
  const PdfReportLabels({
    required this.reportTitle,
    required this.accountLabel,
    required this.periodLabel,
    required this.printedAtLabel,
    required this.noHeader,
    required this.dateHeader,
    required this.categoryHeader,
    required this.notesHeader,
    required this.cashInHeader,
    required this.cashOutHeader,
    required this.totalCashInLabel,
    required this.totalCashOutLabel,
    required this.balanceLabel,
    required this.emptyTransactionsText,
  });

  final String reportTitle;
  final String accountLabel;
  final String periodLabel;
  final String printedAtLabel;
  final String noHeader;
  final String dateHeader;
  final String categoryHeader;
  final String notesHeader;
  final String cashInHeader;
  final String cashOutHeader;
  final String totalCashInLabel;
  final String totalCashOutLabel;
  final String balanceLabel;
  final String emptyTransactionsText;
}

/// Generates financial report PDFs and saves them manually to a user-chosen folder.
class PdfExportService {
  /// Builds raw PDF bytes for [account] and its [transactions].
  Future<Uint8List> buildReportPdf({
    required AccountModel account,
    required List<TransactionWithCategory> transactions,
    required String periodDescription,
    required String localeCode,
    required PdfReportLabels labels,
  }) async {
    final doc = pw.Document(
      title: '${labels.reportTitle} - ${account.name}',
      author: 'NafasGaji',
    );

    var totalCashIn = 0;
    var totalCashOut = 0;
    for (final item in transactions) {
      if (item.transaction.type == TransactionType.cashIn) {
        totalCashIn += item.transaction.amount;
      } else {
        totalCashOut += item.transaction.amount;
      }
    }
    final balance = totalCashIn - totalCashOut;
    final printedAt = DateFormatter.formatTimestamp(DateTime.now(), localeCode);

    // Order chronologically (oldest -> newest) inside printed report for natural ledger reading.
    final ordered = [...transactions]..sort((a, b) {
        final cmp = a.transaction.date.compareTo(b.transaction.date);
        if (cmp != 0) return cmp;
        return a.transaction.id.compareTo(b.transaction.id);
      });

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        header: (context) => _buildHeader(
          account: account,
          periodDescription: periodDescription,
          printedAt: printedAt,
          labels: labels,
        ),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 12),
          child: pw.Text(
            'NafasGaji • ${context.pageNumber} / ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ),
        build: (context) => [
          pw.SizedBox(height: 12),
          if (ordered.isEmpty)
            pw.Container(
              padding: const pw.EdgeInsets.all(20),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey300),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Center(
                child: pw.Text(
                  labels.emptyTransactionsText,
                  style: const pw.TextStyle(
                    fontSize: 11,
                    color: PdfColors.grey700,
                  ),
                ),
              ),
            )
          else
            pw.TableHelper.fromTextArray(
              border: pw.TableBorder.all(
                color: PdfColors.grey300,
                width: 0.6,
              ),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 9.5,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColor.fromInt(0xFF0F766E),
              ),
              cellStyle: const pw.TextStyle(fontSize: 9),
              oddRowDecoration: const pw.BoxDecoration(
                color: PdfColor.fromInt(0xFFF6FAF9),
              ),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 5,
              ),
              columnWidths: {
                0: const pw.FixedColumnWidth(26),
                1: const pw.FixedColumnWidth(72),
                2: const pw.FlexColumnWidth(1.4),
                3: const pw.FlexColumnWidth(2.0),
                4: const pw.FixedColumnWidth(84),
                5: const pw.FixedColumnWidth(84),
              },
              cellAlignments: {
                0: pw.Alignment.center,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.centerLeft,
                3: pw.Alignment.centerLeft,
                4: pw.Alignment.centerRight,
                5: pw.Alignment.centerRight,
              },
              headers: [
                labels.noHeader,
                labels.dateHeader,
                labels.categoryHeader,
                labels.notesHeader,
                labels.cashInHeader,
                labels.cashOutHeader,
              ],
              data: List<List<String>>.generate(ordered.length, (index) {
                final item = ordered[index];
                final tx = item.transaction;
                final isCashIn = tx.type == TransactionType.cashIn;
                return [
                  '${index + 1}',
                  DateFormatter.formatShortDate(tx.date, localeCode),
                  CategoryLocalizer.displayName(item.category.name, localeCode),
                  tx.notes.isEmpty ? '-' : tx.notes,
                  isCashIn ? CurrencyFormatter.formatRupiah(tx.amount) : '-',
                  !isCashIn ? CurrencyFormatter.formatRupiah(tx.amount) : '-',
                ];
              }),
            ),
          pw.SizedBox(height: 16),
          _buildSummaryBox(
            totalCashIn: totalCashIn,
            totalCashOut: totalCashOut,
            balance: balance,
            labels: labels,
          ),
        ],
      ),
    );

    return doc.save();
  }

  pw.Widget _buildHeader({
    required AccountModel account,
    required String periodDescription,
    required String printedAt,
    required PdfReportLabels labels,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: PdfColor.fromInt(0xFF0F766E), width: 1.5),
        ),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            labels.reportTitle,
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor.fromInt(0xFF0F766E),
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                '${labels.accountLabel}: ${account.name}',
                style: pw.TextStyle(
                  fontSize: 10.5,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                '${labels.printedAtLabel}: $printedAt',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
              ),
            ],
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            '${labels.periodLabel}: $periodDescription',
            style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey800),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildSummaryBox({
    required int totalCashIn,
    required int totalCashOut,
    required int balance,
    required PdfReportLabels labels,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: const PdfColor.fromInt(0xFFF1F5F9),
        borderRadius: pw.BorderRadius.circular(6),
        border: pw.Border.all(color: PdfColors.grey400, width: 0.8),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          _summaryMetric(
            label: labels.totalCashInLabel,
            value: CurrencyFormatter.formatRupiah(totalCashIn),
            valueColor: const PdfColor.fromInt(0xFF0E7C4D),
          ),
          _summaryMetric(
            label: labels.totalCashOutLabel,
            value: CurrencyFormatter.formatRupiah(totalCashOut),
            valueColor: const PdfColor.fromInt(0xFFC62828),
          ),
          _summaryMetric(
            label: labels.balanceLabel,
            value: CurrencyFormatter.formatRupiah(balance),
            valueColor: balance >= 0
                ? const PdfColor.fromInt(0xFF0F766E)
                : const PdfColor.fromInt(0xFFC62828),
          ),
        ],
      ),
    );
  }

  pw.Widget _summaryMetric({
    required String label,
    required String value,
    required PdfColor valueColor,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  /// Prompts the user to manually pick a destination folder/file via Android SAF
  /// (or platform save dialog) and saves [pdfBytes].
  ///
  /// Returns the saved path/URI string, or `null` if cancelled.
  Future<String?> savePdfToFolder({
    required Uint8List pdfBytes,
    required String suggestedFileName,
  }) async {
    final sanitizedName = suggestedFileName.endsWith('.pdf')
        ? suggestedFileName
        : '$suggestedFileName.pdf';

    // Uses Android Storage Access Framework (SAF) so the user can pick any
    // destination folder and file name without legacy storage permissions.
    final outputUri = await FilePicker.saveFile(
      dialogTitle: sanitizedName,
      fileName: sanitizedName,
      mimeType: 'application/pdf',
      bytes: pdfBytes,
    );

    if (outputUri == null) {
      return null;
    }

    return outputUri.scheme == 'file'
        ? outputUri.toFilePath()
        : Uri.decodeComponent(outputUri.toString());
  }

  /// Opens the native Android/system print preview dialog for [pdfBytes].
  Future<void> previewAndPrintPdf({
    required Uint8List pdfBytes,
    required String fileName,
  }) async {
    await Printing.layoutPdf(
      name: fileName,
      onLayout: (_) async => pdfBytes,
    );
  }

  String buildSuggestedFileName(String accountName) {
    final safeAccount = accountName
        .trim()
        .replaceAll(RegExp(r'[^a-zA-Z0-9_\- ]'), '')
        .replaceAll(RegExp(r'\s+'), '_');
    final datePart = DateFormatter.formatFileDate(DateTime.now());
    final prefix = safeAccount.isEmpty ? 'Account' : safeAccount;
    return 'NafasGaji_${prefix}_$datePart.pdf';
  }
}
