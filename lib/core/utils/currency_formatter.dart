import 'package:flutter/services.dart';

/// Formats whole-number Indonesian Rupiah values as requested: `Rp.2.474.722`.
class CurrencyFormatter {
  CurrencyFormatter._();

  /// Formats an integer Rupiah amount with dot thousand separators.
  /// Example: `2474722` -> `Rp.2.474.722`, `-50000` -> `-Rp.50.000`.
  static String formatRupiah(int amount) {
    final isNegative = amount < 0;
    final formattedDigits = formatDigits(amount.abs());
    return isNegative ? '-Rp.$formattedDigits' : 'Rp.$formattedDigits';
  }

  /// Formats a non-negative integer with dot thousand separators without prefix.
  /// Example: `2474722` -> `2.474.722`.
  static String formatDigits(int value) {
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  /// Parses formatted or raw numeric text (e.g. `Rp.2.474.722` or `2.474.722`)
  /// into an integer. Returns `null` if no digits are present.
  static int? parseRupiah(String input) {
    final digitsOnly = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return null;
    return int.tryParse(digitsOnly);
  }
}

/// Live TextInputFormatter that keeps only digits and inserts dot thousand
/// separators as the user types (e.g., `2474722` -> `2.474.722`).
class RupiahInputFormatter extends TextInputFormatter {
  const RupiahInputFormatter({this.maxDigits = 15});

  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final rawDigits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (rawDigits.isEmpty) {
      return const TextEditingValue();
    }

    // Strip leading zeros while keeping a single '0' if all zeros.
    final normalized = rawDigits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final clamped = normalized.length > maxDigits
        ? normalized.substring(0, maxDigits)
        : normalized;

    final parsed = int.tryParse(clamped);
    if (parsed == null) return oldValue;

    final formatted = CurrencyFormatter.formatDigits(parsed);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
