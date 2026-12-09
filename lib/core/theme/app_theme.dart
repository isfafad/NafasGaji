import 'package:flutter/material.dart';

/// Semantic financial color palette with WCAG AA contrast for Light & Dark modes.
class FinancialColors extends ThemeExtension<FinancialColors> {
  const FinancialColors({
    required this.cashIn,
    required this.onCashIn,
    required this.cashInContainer,
    required this.onCashInContainer,
    required this.cashOut,
    required this.onCashOut,
    required this.cashOutContainer,
    required this.onCashOutContainer,
    required this.balancePositive,
    required this.balanceNegative,
  });

  final Color cashIn;
  final Color onCashIn;
  final Color cashInContainer;
  final Color onCashInContainer;
  final Color cashOut;
  final Color onCashOut;
  final Color cashOutContainer;
  final Color onCashOutContainer;
  final Color balancePositive;
  final Color balanceNegative;

  static const light = FinancialColors(
    cashIn: Color(0xFF0B6B41),
    onCashIn: Colors.white,
    cashInContainer: Color(0xFFD8F3E5),
    onCashInContainer: Color(0xFF064026),
    cashOut: Color(0xFFB71C1C),
    onCashOut: Colors.white,
    cashOutContainer: Color(0xFFFDE2E2),
    onCashOutContainer: Color(0xFF5F1010),
    balancePositive: Color(0xFF0B6B41),
    balanceNegative: Color(0xFFB71C1C),
  );

  static const dark = FinancialColors(
    cashIn: Color(0xFF66DF9F),
    onCashIn: Color(0xFF003820),
    cashInContainer: Color(0xFF13442D),
    onCashInContainer: Color(0xFFD4F8E4),
    cashOut: Color(0xFFFF8A80),
    onCashOut: Color(0xFF4A0A0A),
    cashOutContainer: Color(0xFF561B1B),
    onCashOutContainer: Color(0xFFFFDAD6),
    balancePositive: Color(0xFF66DF9F),
    balanceNegative: Color(0xFFFF8A80),
  );

  @override
  FinancialColors copyWith({
    Color? cashIn,
    Color? onCashIn,
    Color? cashInContainer,
    Color? onCashInContainer,
    Color? cashOut,
    Color? onCashOut,
    Color? cashOutContainer,
    Color? onCashOutContainer,
    Color? balancePositive,
    Color? balanceNegative,
  }) {
    return FinancialColors(
      cashIn: cashIn ?? this.cashIn,
      onCashIn: onCashIn ?? this.onCashIn,
      cashInContainer: cashInContainer ?? this.cashInContainer,
      onCashInContainer: onCashInContainer ?? this.onCashInContainer,
      cashOut: cashOut ?? this.cashOut,
      onCashOut: onCashOut ?? this.onCashOut,
      cashOutContainer: cashOutContainer ?? this.cashOutContainer,
      onCashOutContainer: onCashOutContainer ?? this.onCashOutContainer,
      balancePositive: balancePositive ?? this.balancePositive,
      balanceNegative: balanceNegative ?? this.balanceNegative,
    );
  }

  @override
  FinancialColors lerp(ThemeExtension<FinancialColors>? other, double t) {
    if (other is! FinancialColors) return this;
    return FinancialColors(
      cashIn: Color.lerp(cashIn, other.cashIn, t)!,
      onCashIn: Color.lerp(onCashIn, other.onCashIn, t)!,
      cashInContainer: Color.lerp(cashInContainer, other.cashInContainer, t)!,
      onCashInContainer:
          Color.lerp(onCashInContainer, other.onCashInContainer, t)!,
      cashOut: Color.lerp(cashOut, other.cashOut, t)!,
      onCashOut: Color.lerp(onCashOut, other.onCashOut, t)!,
      cashOutContainer:
          Color.lerp(cashOutContainer, other.cashOutContainer, t)!,
      onCashOutContainer:
          Color.lerp(onCashOutContainer, other.onCashOutContainer, t)!,
      balancePositive: Color.lerp(balancePositive, other.balancePositive, t)!,
      balanceNegative: Color.lerp(balanceNegative, other.balanceNegative, t)!,
    );
  }
}

/// Computes a high-contrast foreground color (white or black) for any swatch.
Color foregroundForColor(Color background) {
  return ThemeData.estimateBrightnessForColor(background) == Brightness.dark
      ? Colors.white
      : Colors.black;
}

/// Curated palette for custom category tags & charts.
const List<int> kCategoryColorPalette = <int>[
  0xFF1B8A5A,
  0xFF00897B,
  0xFF1E88E5,
  0xFF3949AB,
  0xFF5E35B1,
  0xFF8E24AA,
  0xFFD81B60,
  0xFFE53935,
  0xFFFB8C00,
  0xFFF9A825,
  0xFF7CB342,
  0xFF00ACC1,
  0xFF6D4C41,
  0xFF546E7A,
];

class AppTheme {
  AppTheme._();

  static const _seedColor = Color(0xFF0F766E);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.light,
    );
    return _buildTheme(scheme, FinancialColors.light);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.dark,
    );
    return _buildTheme(scheme, FinancialColors.dark);
  }

  static ThemeData _buildTheme(
    ColorScheme scheme,
    FinancialColors financialColors,
  ) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      extensions: <ThemeExtension<dynamic>>[financialColors],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 2,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
        ),
      ),
    );
  }
}

extension FinancialColorsContext on BuildContext {
  FinancialColors get financialColors =>
      Theme.of(this).extension<FinancialColors>() ?? FinancialColors.light;
}
