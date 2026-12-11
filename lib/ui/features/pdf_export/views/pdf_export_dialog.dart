import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../data/services/pdf_export_service.dart';
import '../../../../domain/models/account_model.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/pdf_export_view_model.dart';

/// Compact modal dialog allowing the user to pick the report date scope and
/// either save the PDF manually to a folder (Android SAF) or open print preview.
class PdfExportDialog extends ConsumerStatefulWidget {
  const PdfExportDialog({
    super.key,
    required this.account,
  });

  final AccountModel account;

  @override
  ConsumerState<PdfExportDialog> createState() => _PdfExportDialogState();
}

class _PdfExportDialogState extends ConsumerState<PdfExportDialog> {
  PdfExportScope _scope = PdfExportScope.allTime;
  late DateTime _selectedMonth;
  late DateTime _customStart;
  late DateTime _customEnd;
  String? _rangeError;

  @override
  void initState() {
    super.initState();
    final now = DateFormatter.dateOnly(DateTime.now());
    _selectedMonth = DateTime(now.year, now.month, 1);
    _customStart = DateFormatter.startOfMonth(now);
    _customEnd = now;
  }

  PdfReportLabels _buildLabels(AppLocalizations l10n) {
    return PdfReportLabels(
      reportTitle: l10n.pdfReportTitle,
      accountLabel: l10n.accounts,
      periodLabel: l10n.pdfPeriod,
      printedAtLabel: l10n.pdfPrintedAt,
      noHeader: l10n.pdfNo,
      dateHeader: l10n.date,
      categoryHeader: l10n.category,
      notesHeader: l10n.notes,
      cashInHeader: l10n.cashIn,
      cashOutHeader: l10n.cashOut,
      totalCashInLabel: l10n.totalCashIn,
      totalCashOutLabel: l10n.totalCashOut,
      balanceLabel: l10n.balance,
      emptyTransactionsText: l10n.noTransactionsTitle,
    );
  }

  (DateTime?, DateTime?, String)? _resolvePeriod(
    AppLocalizations l10n,
    String localeCode,
  ) {
    setState(() => _rangeError = null);
    switch (_scope) {
      case PdfExportScope.allTime:
        return (null, null, l10n.allTime);
      case PdfExportScope.monthly:
        final start = DateFormatter.startOfMonth(_selectedMonth);
        final end = DateFormatter.endOfMonth(_selectedMonth);
        return (
          start,
          end,
          DateFormatter.formatMonthYear(_selectedMonth, localeCode),
        );
      case PdfExportScope.customRange:
        if (_customStart.isAfter(_customEnd)) {
          setState(() => _rangeError = l10n.invalidDateRange);
          return null;
        }
        final desc =
            '${DateFormatter.formatShortDate(_customStart, localeCode)} - '
            '${DateFormatter.formatShortDate(_customEnd, localeCode)}';
        return (_customStart, _customEnd, desc);
    }
  }

  Future<void> _saveToFolder() async {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final resolved = _resolvePeriod(l10n, localeCode);
    if (resolved == null) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      final savedPath = await ref
          .read(pdfExportViewModelProvider.notifier)
          .exportAndSaveToFolder(
            account: widget.account,
            localeCode: localeCode,
            labels: _buildLabels(l10n),
            periodDescription: resolved.$3,
            startDate: resolved.$1,
            endDate: resolved.$2,
          );

      if (!mounted) return;
      navigator.pop();
      if (savedPath == null) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.pdfSaveCancelled)));
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.pdfSavedSuccess(savedPath)),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.pdfExportError(e.toString()))),
      );
    }
  }

  Future<void> _previewAndPrint() async {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final resolved = _resolvePeriod(l10n, localeCode);
    if (resolved == null) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      await ref.read(pdfExportViewModelProvider.notifier).previewAndPrint(
            account: widget.account,
            localeCode: localeCode,
            labels: _buildLabels(l10n),
            periodDescription: resolved.$3,
            startDate: resolved.$1,
            endDate: resolved.$2,
          );
      if (mounted) navigator.pop();
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.pdfExportError(e.toString()))),
      );
    }
  }

  Future<void> _pickCustomDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _customStart : _customEnd,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _customStart = DateFormatter.dateOnly(picked);
        } else {
          _customEnd = DateFormatter.dateOnly(picked);
        }
        _rangeError = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final isExporting = ref.watch(pdfExportViewModelProvider);
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(l10n.exportPdfTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${l10n.accounts}: ${widget.account.name}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.exportScope,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: Text(
                    l10n.allTime,
                    style: const TextStyle(fontSize: 12),
                  ),
                  selected: _scope == PdfExportScope.allTime,
                  onSelected: (_) => setState(() {
                    _scope = PdfExportScope.allTime;
                    _rangeError = null;
                  }),
                ),
                ChoiceChip(
                  label: Text(
                    l10n.monthly,
                    style: const TextStyle(fontSize: 12),
                  ),
                  selected: _scope == PdfExportScope.monthly,
                  onSelected: (_) => setState(() {
                    _scope = PdfExportScope.monthly;
                    _rangeError = null;
                  }),
                ),
                ChoiceChip(
                  label: Text(
                    l10n.customRange,
                    style: const TextStyle(fontSize: 12),
                  ),
                  selected: _scope == PdfExportScope.customRange,
                  onSelected: (_) => setState(() {
                    _scope = PdfExportScope.customRange;
                    _rangeError = null;
                  }),
                ),
              ],
            ),
            if (_scope == PdfExportScope.monthly) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: () {
                      setState(() {
                        _selectedMonth = DateTime(
                          _selectedMonth.year,
                          _selectedMonth.month - 1,
                          1,
                        );
                      });
                    },
                  ),
                  Expanded(
                    child: Text(
                      DateFormatter.formatMonthYear(_selectedMonth, localeCode),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: () {
                      setState(() {
                        _selectedMonth = DateTime(
                          _selectedMonth.year,
                          _selectedMonth.month + 1,
                          1,
                        );
                      });
                    },
                  ),
                ],
              ),
            ],
            if (_scope == PdfExportScope.customRange) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _pickCustomDate(isStart: true),
                icon: const Icon(Icons.date_range_outlined, size: 16),
                label: Text(
                  '${l10n.startDate}: ${DateFormatter.formatShortDate(_customStart, localeCode)}',
                  style: const TextStyle(fontSize: 12.5),
                ),
              ),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                onPressed: () => _pickCustomDate(isStart: false),
                icon: const Icon(Icons.date_range_outlined, size: 16),
                label: Text(
                  '${l10n.endDate}: ${DateFormatter.formatShortDate(_customEnd, localeCode)}',
                  style: const TextStyle(fontSize: 12.5),
                ),
              ),
              if (_rangeError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _rangeError!,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: isExporting ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        OutlinedButton.icon(
          onPressed: isExporting ? null : _previewAndPrint,
          icon: const Icon(Icons.print_outlined, size: 16),
          label: Text(l10n.previewAndPrint),
        ),
        FilledButton.icon(
          onPressed: isExporting ? null : _saveToFolder,
          icon: isExporting
              ? const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.folder_outlined, size: 16),
          label: Text(l10n.savePdfToFolder),
        ),
      ],
    );
  }
}
