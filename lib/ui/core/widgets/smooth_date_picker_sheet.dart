import 'package:flutter/material.dart';

import '../../../core/utils/date_formatter.dart';
import '../../../l10n/app_localizations.dart';

/// Opens a lightweight, 60fps bottom-sheet calendar picker with instant 1-tap
/// day selection, Today/Yesterday shortcuts, and a quick Month/Year switcher.
///
/// Unfocuses any open keyboard first so the sheet transition never fights IME
/// resize animations.
Future<DateTime?> showSmoothDatePickerSheet({
  required BuildContext context,
  required DateTime initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) async {
  final hasKeyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
  FocusManager.instance.primaryFocus?.unfocus();
  if (hasKeyboard) {
    await Future<void>.delayed(const Duration(milliseconds: 90));
    if (!context.mounted) return null;
  }

  final minDate = DateFormatter.dateOnly(firstDate ?? DateTime(2000, 1, 1));
  final maxDate = DateFormatter.dateOnly(lastDate ?? DateTime(2100, 12, 31));
  final clampedInitial = _clampDate(
    DateFormatter.dateOnly(initialDate),
    minDate,
    maxDate,
  );

  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => _SmoothDatePickerSheet(
      initialDate: clampedInitial,
      firstDate: minDate,
      lastDate: maxDate,
    ),
  );
}

DateTime _clampDate(DateTime date, DateTime minDate, DateTime maxDate) {
  if (date.isBefore(minDate)) return minDate;
  if (date.isAfter(maxDate)) return maxDate;
  return date;
}

class _SmoothDatePickerSheet extends StatefulWidget {
  const _SmoothDatePickerSheet({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<_SmoothDatePickerSheet> createState() => _SmoothDatePickerSheetState();
}

class _SmoothDatePickerSheetState extends State<_SmoothDatePickerSheet> {
  late DateTime _visibleMonth;
  bool _pickingMonthYear = false;

  static const _weekdaysId = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const _weekdaysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _monthsId = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  static const _monthsEn = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  void initState() {
    super.initState();
    _visibleMonth = DateTime(widget.initialDate.year, widget.initialDate.month);
  }

  void _shiftMonth(int delta) {
    final next = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    final minMonth = DateTime(widget.firstDate.year, widget.firstDate.month);
    final maxMonth = DateTime(widget.lastDate.year, widget.lastDate.month);
    if (next.isBefore(minMonth) || next.isAfter(maxMonth)) return;
    setState(() => _visibleMonth = next);
  }

  void _shiftYear(int delta) {
    final nextYear = _visibleMonth.year + delta;
    if (nextYear < widget.firstDate.year || nextYear > widget.lastDate.year) {
      return;
    }
    setState(() => _visibleMonth = DateTime(nextYear, _visibleMonth.month));
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isWithinRange(DateTime day) =>
      !day.isBefore(widget.firstDate) && !day.isAfter(widget.lastDate);

  void _pickAndClose(DateTime date) {
    if (!_isWithinRange(date)) return;
    Navigator.of(context).pop(DateFormatter.dateOnly(date));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final today = DateFormatter.dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    final weekdays = localeCode == 'en' ? _weekdaysEn : _weekdaysId;
    final monthNames = localeCode == 'en' ? _monthsEn : _monthsId;

    return SafeArea(
      child: RepaintBoundary(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Title + Quick Shortcuts (Hari Ini / Kemarin)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.selectDate,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  _QuickShortcutPill(
                    label: l10n.yesterday,
                    isSelected: _isSameDay(widget.initialDate, yesterday),
                    onTap: () => _pickAndClose(yesterday),
                  ),
                  const SizedBox(width: 6),
                  _QuickShortcutPill(
                    label: l10n.today,
                    isSelected: _isSameDay(widget.initialDate, today),
                    onTap: () => _pickAndClose(today),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Month / Year Navigation Bar
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Row(
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.chevron_left_rounded, size: 20),
                      onPressed: () =>
                          _pickingMonthYear ? _shiftYear(-1) : _shiftMonth(-1),
                    ),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => setState(
                          () => _pickingMonthYear = !_pickingMonthYear,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _pickingMonthYear
                                  ? '${_visibleMonth.year}'
                                  : DateFormatter.formatMonthYear(
                                      _visibleMonth,
                                      localeCode,
                                    ),
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              _pickingMonthYear
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.chevron_right_rounded, size: 20),
                      onPressed: () =>
                          _pickingMonthYear ? _shiftYear(1) : _shiftMonth(1),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Calendar Body: either 12-Month Grid or Single-Month Day Grid
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 160),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: _pickingMonthYear
                    ? _buildMonthGrid(theme, monthNames)
                    : _buildDayGrid(theme, weekdays, today),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonthGrid(ThemeData theme, List<String> monthNames) {
    return Column(
      key: ValueKey('months_${_visibleMonth.year}'),
      children: List<Widget>.generate(3, (rowIndex) {
        return Padding(
          padding: EdgeInsets.only(bottom: rowIndex < 2 ? 8 : 0),
          child: Row(
            children: List<Widget>.generate(4, (colIndex) {
              final monthNum = rowIndex * 4 + colIndex + 1;
              final isCurrent = _visibleMonth.month == monthNum;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: colIndex < 3 ? 6 : 0),
                  child: Material(
                    color: isCurrent
                        ? theme.colorScheme.primary
                        : theme.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        setState(() {
                          _visibleMonth =
                              DateTime(_visibleMonth.year, monthNum);
                          _pickingMonthYear = false;
                        });
                      },
                      child: SizedBox(
                        height: 44,
                        child: Center(
                          child: Text(
                            monthNames[monthNum - 1],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isCurrent
                                  ? theme.colorScheme.onPrimary
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      }),
    );
  }

  Widget _buildDayGrid(
    ThemeData theme,
    List<String> weekdays,
    DateTime today,
  ) {
    final firstOfMonth = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    final daysInMonth =
        DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    final leadingBlanks = firstOfMonth.weekday - DateTime.monday; // 0..6
    final totalCells = leadingBlanks + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    return Column(
      key: ValueKey('days_${_visibleMonth.year}_${_visibleMonth.month}'),
      children: [
        // Weekday Headers
        Row(
          children: weekdays.map((label) {
            return Expanded(
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 6),

        // Compact 5 or 6 Weeks Grid
        ...List<Widget>.generate(rowCount, (weekIdx) {
          return Row(
            children: List<Widget>.generate(7, (dayIdx) {
              final cellIndex = weekIdx * 7 + dayIdx;
              final dayNumber = cellIndex - leadingBlanks + 1;

              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const Expanded(child: SizedBox(height: 38));
              }

              final date = DateTime(
                _visibleMonth.year,
                _visibleMonth.month,
                dayNumber,
              );
              final isSelected = _isSameDay(date, widget.initialDate);
              final isToday = _isSameDay(date, today);
              final enabled = _isWithinRange(date);

              return Expanded(
                child: SizedBox(
                  height: 38,
                  child: Center(
                    child: Material(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : Colors.transparent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: enabled ? () => _pickAndClose(date) : null,
                        child: Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: isToday && !isSelected
                              ? BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: theme.colorScheme.primary,
                                    width: 1.5,
                                  ),
                                )
                              : null,
                          child: Text(
                            '$dayNumber',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected || isToday
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: !enabled
                                  ? theme.colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.35)
                                  : isSelected
                                      ? theme.colorScheme.onPrimary
                                      : isToday
                                          ? theme.colorScheme.primary
                                          : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          );
        }),
      ],
    );
  }
}

class _QuickShortcutPill extends StatelessWidget {
  const _QuickShortcutPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: isSelected
          ? theme.colorScheme.primaryContainer
          : theme.colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: isSelected
                  ? theme.colorScheme.onPrimaryContainer
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
