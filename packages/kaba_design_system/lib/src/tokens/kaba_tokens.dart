import 'package:material_ui/material_ui.dart';

/// Jetons extraits du frontmatter de DESIGN.md (charte Stitch « Lomé Urban Courier »).
/// Les couleurs d'action (boutons, badges, ombres) viennent des sections
/// Components et Elevation du même document.
abstract final class KabaColors {
  static const surface = Color(0xFFF9F9FF);
  static const surfaceDim = Color(0xFFCFDAF2);
  static const surfaceBright = Color(0xFFF9F9FF);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceContainerLow = Color(0xFFF0F3FF);
  static const surfaceContainer = Color(0xFFE7EEFF);
  static const surfaceContainerHigh = Color(0xFFDEE8FF);
  static const surfaceContainerHighest = Color(0xFFD8E3FB);
  static const onSurface = Color(0xFF111C2D);
  static const onSurfaceVariant = Color(0xFF5B4039);
  static const inverseSurface = Color(0xFF263143);
  static const inverseOnSurface = Color(0xFFECF1FF);
  static const outline = Color(0xFF907067);
  static const outlineVariant = Color(0xFFE4BEB4);
  static const surfaceTint = Color(0xFFB02F00);
  static const primary = Color(0xFFB02F00);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFFFF5722);
  static const onPrimaryContainer = Color(0xFF541200);
  static const inversePrimary = Color(0xFFFFB5A0);
  static const secondary = Color(0xFF006C49);
  static const onSecondary = Color(0xFFFFFFFF);
  static const secondaryContainer = Color(0xFF6CF8BB);
  static const onSecondaryContainer = Color(0xFF00714D);
  static const tertiary = Color(0xFF855300);
  static const onTertiary = Color(0xFFFFFFFF);
  static const tertiaryContainer = Color(0xFFCA8100);
  static const onTertiaryContainer = Color(0xFF3E2400);
  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onErrorContainer = Color(0xFF93000A);
  static const primaryFixed = Color(0xFFFFDBD1);
  static const primaryFixedDim = Color(0xFFFFB5A0);
  static const onPrimaryFixed = Color(0xFF3B0900);
  static const onPrimaryFixedVariant = Color(0xFF862200);
  static const secondaryFixed = Color(0xFF6FFBBE);
  static const secondaryFixedDim = Color(0xFF4EDEA3);
  static const onSecondaryFixed = Color(0xFF002113);
  static const onSecondaryFixedVariant = Color(0xFF005236);
  static const tertiaryFixed = Color(0xFFFFDDB8);
  static const tertiaryFixedDim = Color(0xFFFFB95F);
  static const onTertiaryFixed = Color(0xFF2A1700);
  static const onTertiaryFixedVariant = Color(0xFF653E00);
  static const background = Color(0xFFF9F9FF);
  static const onBackground = Color(0xFF111C2D);
  static const surfaceVariant = Color(0xFFD8E3FB);

  /// Orange d'action (#FF5722) — primary-container, CTA des maquettes.
  static const action = primaryContainer;
  static const actionPressed = Color(0xFFE64A19);
  static const cardBorder = Color(0xFFE2E8F0);
  static const inputFill = Color(0xFFF8F9FA);
  static const navInactive = Color(0xFF64748B);

  static const badgeEnRouteBg = Color.fromRGBO(245, 158, 11, 0.12);
  static const badgeEnRouteText = Color(0xFFB45309);
  static const badgeLivreBg = Color.fromRGBO(16, 185, 129, 0.12);
  static const badgeLivreText = Color(0xFF047857);
  static const badgeExpressBg = Color.fromRGBO(255, 87, 34, 0.12);
  static const badgeExpressText = Color(0xFFC2410C);

  /// Pastels dérivés de la charte Lomé Urban Courier, pour cartes et KPI.
  static const pastelPeach = Color(0xFFFFE6DC);
  static const pastelAmber = Color(0xFFFFF0D4);
  static const pastelMint = Color(0xFFE3F6EE);
  static const pastelSky = Color(0xFFE8EEFF);
  static const pastelClay = Color(0xFFF8EBE6);
  static const pastelSand = Color(0xFFFFF6EA);
  static const header = primaryContainer;
  static const onHeader = onPrimary;
}

/// Rythme 8 pt (4 pt pour les micro-alignements). 1 rem = 16 px.
abstract final class KabaSpacing {
  static const gutter = 16.0;
  static const gutterSm = 12.0;
  static const margin = 16.0;
  static const marginLg = 24.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const touchTarget = 48.0;
  static const buttonPrimary = 52.0;
  static const buttonSecondary = 48.0;
  static const buttonGhost = 40.0;
  static const input = 44.0;
  static const navBar = 64.0;
  static const chip = 36.0;
}

abstract final class KabaRadii {
  static const sm = 8.0;
  static const base = 12.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const header = 36.0;
  static const full = 9999.0;
}

abstract final class KabaElevation {
  static const level1 = [
    BoxShadow(
      color: Color.fromRGBO(30, 41, 59, 0.04),
      blurRadius: 8,
      offset: Offset(0, 2),
      spreadRadius: -2,
    ),
  ];
  static const level2 = [
    BoxShadow(
      color: Color.fromRGBO(30, 41, 59, 0.08),
      blurRadius: 24,
      offset: Offset(0, 8),
      spreadRadius: -4,
    ),
  ];
  static const level3 = [
    BoxShadow(
      color: Color.fromRGBO(30, 41, 59, 0.14),
      blurRadius: 36,
      offset: Offset(0, 16),
      spreadRadius: -6,
    ),
  ];
}

abstract final class KabaType {
  static const _jakarta = 'Plus Jakarta Sans';
  static const _inter = 'Inter';
  static const _package = 'kaba_design_system';

  static TextStyle displayLg({Color? color}) => _style(
        family: _jakarta,
        size: 32,
        weight: FontWeight.w800,
        height: 40 / 32,
        letterSpacing: -0.96,
        color: color,
      );

  static TextStyle headlineLg({Color? color}) => _style(
        family: _jakarta,
        size: 24,
        weight: FontWeight.w700,
        height: 32 / 24,
        letterSpacing: -0.48,
        color: color,
      );

  static TextStyle headlineMd({Color? color}) => _style(
        family: _jakarta,
        size: 20,
        weight: FontWeight.w700,
        height: 28 / 20,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle headlineSm({Color? color}) => _style(
        family: _jakarta,
        size: 18,
        weight: FontWeight.w600,
        height: 24 / 18,
        color: color,
      );

  static TextStyle titleMd({Color? color}) => _style(
        family: _jakarta,
        size: 16,
        weight: FontWeight.w600,
        height: 22 / 16,
        color: color,
      );

  static TextStyle bodyLg({Color? color}) => _style(
        family: _inter,
        size: 16,
        weight: FontWeight.w400,
        height: 24 / 16,
        color: color,
      );

  static TextStyle bodyMd({Color? color}) => _style(
        family: _inter,
        size: 14,
        weight: FontWeight.w400,
        height: 20 / 14,
        color: color,
      );

  static TextStyle bodySm({Color? color}) => _style(
        family: _inter,
        size: 13,
        weight: FontWeight.w400,
        height: 18 / 13,
        color: color,
      );

  static TextStyle labelLg({Color? color}) => _style(
        family: _jakarta,
        size: 14,
        weight: FontWeight.w600,
        height: 20 / 14,
        color: color,
      );

  static TextStyle labelMd({Color? color}) => _style(
        family: _jakarta,
        size: 12,
        weight: FontWeight.w600,
        height: 16 / 12,
        letterSpacing: 0.24,
        color: color,
      );

  static TextStyle labelSm({Color? color}) => _style(
        family: _jakarta,
        size: 11,
        weight: FontWeight.w700,
        height: 14 / 11,
        letterSpacing: 0.44,
        color: color,
      );

  static TextStyle currency({Color? color}) => _style(
        family: _jakarta,
        size: 24,
        weight: FontWeight.w800,
        height: 28 / 24,
        letterSpacing: -0.48,
        color: color,
      );

  static TextStyle _style({
    required String family,
    required double size,
    required FontWeight weight,
    required double height,
    double letterSpacing = 0,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: family,
      package: _package,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color ?? KabaColors.onSurface,
    );
  }
}
