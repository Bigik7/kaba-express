import 'package:material_ui/material_ui.dart';

import '../tokens/kaba_tokens.dart';

abstract final class KabaTheme {
  static ThemeData light() {
    final scheme = const ColorScheme(
      brightness: Brightness.light,
      primary: KabaColors.action,
      onPrimary: KabaColors.onPrimary,
      secondary: KabaColors.secondary,
      onSecondary: KabaColors.onSecondary,
      error: KabaColors.error,
      onError: KabaColors.onError,
      surface: KabaColors.surface,
      onSurface: KabaColors.onSurface,
    ).copyWith(
      primaryContainer: KabaColors.primaryFixed,
      onPrimaryContainer: KabaColors.onPrimaryContainer,
      secondaryContainer: KabaColors.secondaryContainer,
      onSecondaryContainer: KabaColors.onSecondaryContainer,
      tertiary: KabaColors.tertiary,
      onTertiary: KabaColors.onTertiary,
      tertiaryContainer: KabaColors.tertiaryContainer,
      onTertiaryContainer: KabaColors.onTertiaryContainer,
      errorContainer: KabaColors.errorContainer,
      onErrorContainer: KabaColors.onErrorContainer,
      surfaceDim: KabaColors.surfaceDim,
      surfaceBright: KabaColors.surfaceBright,
      surfaceContainerLowest: KabaColors.surfaceContainerLowest,
      surfaceContainerLow: KabaColors.surfaceContainerLow,
      surfaceContainer: KabaColors.surfaceContainer,
      surfaceContainerHigh: KabaColors.surfaceContainerHigh,
      surfaceContainerHighest: KabaColors.surfaceContainerHighest,
      onSurfaceVariant: KabaColors.onSurfaceVariant,
      outline: KabaColors.outline,
      outlineVariant: KabaColors.outlineVariant,
      inverseSurface: KabaColors.inverseSurface,
      onInverseSurface: KabaColors.inverseOnSurface,
      inversePrimary: KabaColors.inversePrimary,
      surfaceTint: KabaColors.surfaceTint,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: KabaColors.surface,
      textTheme: TextTheme(
        displayLarge: KabaType.displayLg(),
        headlineLarge: KabaType.headlineLg(),
        headlineMedium: KabaType.headlineMd(),
        headlineSmall: KabaType.headlineSm(),
        titleMedium: KabaType.titleMd(),
        bodyLarge: KabaType.bodyLg(),
        bodyMedium: KabaType.bodyMd(),
        bodySmall: KabaType.bodySm(),
        labelLarge: KabaType.labelLg(),
        labelMedium: KabaType.labelMd(),
        labelSmall: KabaType.labelSm(),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: KabaColors.surface,
        foregroundColor: KabaColors.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: KabaType.headlineSm(),
      ),
      dividerColor: KabaColors.cardBorder,
    );
  }
}
