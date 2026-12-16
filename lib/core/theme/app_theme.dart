import 'package:flutter/material.dart';

/// Semantic financial color tokens for Light & Dark modes.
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
    cashIn: Color(0xFF059669),
    onCashIn: Colors.white,
    cashInContainer: Color(0xFFECFDF5),
    onCashInContainer: Color(0xFF065F46),
    cashOut: Color(0xFFDC2626),
    onCashOut: Colors.white,
    cashOutContainer: Color(0xFFFEF2F2),
    onCashOutContainer: Color(0xFF991B1B),
    balancePositive: Color(0xFF059669),
    balanceNegative: Color(0xFFDC2626),
  );

  static const dark = FinancialColors(
    cashIn: Color(0xFF34D399),
    onCashIn: Color(0xFF022C22),
    cashInContainer: Color(0xFF064E3B),
    onCashInContainer: Color(0xFFA7F3D0),
    cashOut: Color(0xFFF87171),
    onCashOut: Color(0xFF450A0A),
    cashOutContainer: Color(0xFF7F1D1D),
    onCashOutContainer: Color(0xFFFECACA),
    balancePositive: Color(0xFF34D399),
    balanceNegative: Color(0xFFF87171),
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
      onCashInContainer: Color.lerp(
        onCashInContainer,
        other.onCashInContainer,
        t,
      )!,
      cashOut: Color.lerp(cashOut, other.cashOut, t)!,
      onCashOut: Color.lerp(onCashOut, other.onCashOut, t)!,
      cashOutContainer: Color.lerp(
        cashOutContainer,
        other.cashOutContainer,
        t,
      )!,
      onCashOutContainer: Color.lerp(
        onCashOutContainer,
        other.onCashOutContainer,
        t,
      )!,
      balancePositive: Color.lerp(balancePositive, other.balancePositive, t)!,
      balanceNegative: Color.lerp(balanceNegative, other.balanceNegative, t)!,
    );
  }
}

/// Computes readable foreground color (white or dark) over any swatch.
Color foregroundForColor(Color background) {
  return ThemeData.estimateBrightnessForColor(background) == Brightness.dark
      ? Colors.white
      : const Color(0xFF0F172A);
}

/// Curated palette for category tags & charts.
const List<int> kCategoryColorPalette = <int>[
  0xFF059669,
  0xFF0D9488,
  0xFF0284C7,
  0xFF2563EB,
  0xFF4F46E5,
  0xFF7C3AED,
  0xFFC026D3,
  0xFFDB2777,
  0xFFDC2626,
  0xFFEA580C,
  0xFFD97706,
  0xFF65A30D,
  0xFF57534E,
  0xFF475569,
];

class AppTheme {
  AppTheme._();

  static const _seedColor = Color(0xFF0F766E);

  static ThemeData light() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.light,
    );
    final scheme = baseScheme.copyWith(
      surface: Colors.white,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFF8FAFC),
      surfaceContainer: const Color(0xFFF1F5F9),
      surfaceContainerHigh: const Color(0xFFE2E8F0),
      outlineVariant: const Color(0xFFE2E8F0),
    );
    return _buildTheme(
      scheme: scheme,
      scaffoldBg: const Color(0xFFF6F8FA),
      financialColors: FinancialColors.light,
    );
  }

  static ThemeData dark() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.dark,
    );
    final scheme = baseScheme.copyWith(
      surface: const Color(0xFF162032),
      surfaceContainerLowest: const Color(0xFF0B1220),
      surfaceContainerLow: const Color(0xFF111A2B),
      surfaceContainer: const Color(0xFF0F172A),
      surfaceContainerHigh: const Color(0xFF243247),
      outlineVariant: const Color(0xFF2A3A52),
    );
    return _buildTheme(
      scheme: scheme,
      scaffoldBg: const Color(0xFF0B1220),
      financialColors: FinancialColors.dark,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required Color scaffoldBg,
    required FinancialColors financialColors,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      visualDensity: VisualDensity.standard,
      extensions: <ThemeExtension<dynamic>>[financialColors],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 54,
        backgroundColor: scaffoldBg,
        foregroundColor: scheme.onSurface,
        titleTextStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 60,
        elevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        labelStyle: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
        hintStyle: TextStyle(
          fontSize: 13,
          color: scheme.onSurfaceVariant.withValues(alpha: 0.65),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
          side: BorderSide(color: scheme.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
    );
  }
}

extension FinancialColorsContext on BuildContext {
  FinancialColors get financialColors =>
      Theme.of(this).extension<FinancialColors>() ?? FinancialColors.light;
}
