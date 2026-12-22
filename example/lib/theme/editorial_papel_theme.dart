import 'package:flutter/material.dart';
import 'package:trama_ui/trama_ui.dart';

/// Identidade visual «Editorial limpo em papel» (LinkedIn estilo 01) para produto.
abstract final class EditorialPapelTheme {
  // Paleta oficial (claro)
  static const Color papel = Color(0xFFF4F1EA);
  static const Color tinta = Color(0xFF121212);
  static const Color marcaTexto = Color(0xFFF5E216);
  static const Color magentaDecor = Color(0xFFE6007E);
  static const Color magentaAcessivel = Color(0xFFC4006B);
  static const Color cinzaApoio = Color(0xFF5A5A5A);
  static const Color cinzaFaixa = Color(0xFFD7D4CD);
  static const Color brancoPapel = Color(0xFFFFFFFF);
  static const Color outlineQuente = Color(0xFF8A857C);
  static const Color disabledQuente = Color(0xFFA8A29A);
  static const Color surfaceVariantClaro = Color(0xFFECE7DC);
  static const Color secondaryContainerClaro = Color(0xFFFCE4F1);
  static const Color onSecondaryContainerClaro = Color(0xFF7A0042);
  static const Color tertiaryContainerClaro = Color(0xFFFFF3A6);

  // Semânticas (independentes da identidade)
  static const Color erro = Color(0xFFB42318);
  static const Color erroContainerClaro = Color(0xFFFEE4E2);
  static const Color onErroContainerClaro = Color(0xFF7A271A);
  static const Color sucesso = Color(0xFF067647);
  static const Color sucessoContainerClaro = Color(0xFFD1FADF);
  static const Color onSucessoContainerClaro = Color(0xFF054F31);
  static const Color aviso = Color(0xFFB54708);
  static const Color avisoContainerClaro = Color(0xFFFEF0C7);
  static const Color onAvisoContainerClaro = Color(0xFF7A2E0E);

  // Escuro (tinta como fundo)
  static const Color fundoEscuro = Color(0xFF141311);
  static const Color surfaceEscuro = Color(0xFF1E1C19);
  static const Color surfaceVariantEscuro = Color(0xFF292620);
  static const Color surfaceContainerEscuro = Color(0xFF3A362F);
  static const Color onSurfaceVariantEscuro = Color(0xFFB8B0A4);
  static const Color magentaClaro = Color(0xFFFF4DA6);
  static const Color onMagentaEscuro = Color(0xFF33001D);
  static const Color secondaryContainerEscuro = Color(0xFF5C0A36);
  static const Color onSecondaryContainerEscuro = Color(0xFFFBD3E8);
  static const Color tertiaryContainerEscuro = Color(0xFF4A4305);
  static const Color onTertiaryContainerEscuro = Color(0xFFFFF6B8);

  static ThemeData get light => _build(brightness: Brightness.light);

  static ThemeData get dark => _build(brightness: Brightness.dark);

  static ThemeData _build({required Brightness brightness}) {
    final isDark = brightness == Brightness.dark;
    final sansFamily = GoogleFonts.notoSans(fontWeight: FontWeight.w400)
        .fontFamily!;
    final serifFamily = GoogleFonts.notoSerif(fontWeight: FontWeight.w700)
        .fontFamily!;

    final colors = isDark ? _darkColors() : _lightColors();
    final typography = _typography(sansFamily, serifFamily);
    final spacing = TrSpacing.regular().copyWith(
      md: 20,
      lg: 28,
      xl: 40,
      xxl: 56,
      xxxl: 72,
      xxxxl: 88,
    );
    final borderRadius = TrBorderRadius.regular().copyWith(
      xs: BorderRadius.circular(2),
      sm: BorderRadius.circular(4),
      md: BorderRadius.circular(8),
      lg: BorderRadius.circular(12),
      xl: BorderRadius.circular(16),
    );
    final shadows = _editorialShadows();

    if (isDark) {
      return TrTheme.dark(
        colors: colors,
        typography: typography,
        spacing: spacing,
        borderRadius: borderRadius,
        shadows: shadows,
        borderWidth: 1.5,
        fontFamily: sansFamily,
      );
    }
    return TrTheme.light(
      colors: colors,
      typography: typography,
      spacing: spacing,
      borderRadius: borderRadius,
      shadows: shadows,
      borderWidth: 1.5,
      fontFamily: sansFamily,
    );
  }

  static TrColors _lightColors() {
    return TrColors.light().copyWith(
      primary: tinta,
      onPrimary: papel,
      primaryContainer: marcaTexto,
      onPrimaryContainer: tinta,
      secondary: magentaAcessivel,
      onSecondary: brancoPapel,
      secondaryContainer: secondaryContainerClaro,
      onSecondaryContainer: onSecondaryContainerClaro,
      tertiary: marcaTexto,
      onTertiary: tinta,
      tertiaryContainer: tertiaryContainerClaro,
      onTertiaryContainer: tinta,
      background: papel,
      backgroundColor: papel,
      surface: brancoPapel,
      surfaceVariant: surfaceVariantClaro,
      surfaceContainerHighest: cinzaFaixa,
      foregroundColor: tinta,
      onSurface: tinta,
      onSurfaceVariant: cinzaApoio,
      inverseSurface: tinta,
      onInverseSurface: papel,
      inversePrimary: marcaTexto,
      outline: outlineQuente,
      outlineVariant: cinzaFaixa,
      disabled: disabledQuente,
      splashColor: const Color(0x33121212),
      highlightColor: const Color(0x1FF5E216),
      scrim: tinta,
      error: erro,
      onError: brancoPapel,
      errorContainer: erroContainerClaro,
      onErrorContainer: onErroContainerClaro,
      success: sucesso,
      successContainer: sucessoContainerClaro,
      onSuccessContainer: onSucessoContainerClaro,
      warning: aviso,
      onWarning: brancoPapel,
      warningContainer: avisoContainerClaro,
      onWarningContainer: onAvisoContainerClaro,
    );
  }

  static TrColors _darkColors() {
    return TrColors.dark().copyWith(
      primary: papel,
      onPrimary: tinta,
      primaryContainer: marcaTexto,
      onPrimaryContainer: tinta,
      secondary: magentaClaro,
      onSecondary: onMagentaEscuro,
      secondaryContainer: secondaryContainerEscuro,
      onSecondaryContainer: onSecondaryContainerEscuro,
      tertiary: marcaTexto,
      onTertiary: tinta,
      tertiaryContainer: tertiaryContainerEscuro,
      onTertiaryContainer: onTertiaryContainerEscuro,
      background: fundoEscuro,
      backgroundColor: fundoEscuro,
      surface: surfaceEscuro,
      surfaceVariant: surfaceVariantEscuro,
      surfaceContainerHighest: surfaceContainerEscuro,
      foregroundColor: papel,
      onSurface: papel,
      onSurfaceVariant: onSurfaceVariantEscuro,
      inverseSurface: papel,
      onInverseSurface: tinta,
      inversePrimary: tinta,
      outline: outlineQuente,
      outlineVariant: surfaceContainerEscuro,
      disabled: onSurfaceVariantEscuro,
      splashColor: const Color(0x33F4F1EA),
      highlightColor: const Color(0x1FF5E216),
      scrim: tinta,
      error: const Color(0xFFF97066),
      onError: const Color(0xFF7A271A),
      errorContainer: const Color(0xFF7A271A),
      onErrorContainer: const Color(0xFFFEE4E2),
      success: const Color(0xFF32D583),
      successContainer: const Color(0xFF054F31),
      onSuccessContainer: const Color(0xFFD1FADF),
      warning: const Color(0xFFFDB022),
      onWarning: const Color(0xFF7A2E0E),
      warningContainer: const Color(0xFF7A2E0E),
      onWarningContainer: const Color(0xFFFEF0C7),
    );
  }

  static TrTypography _typography(String sans, String serif) {
    TextStyle serifStyle(
      TextStyle base, {
      double? height,
      FontStyle? fontStyle,
    }) {
      return base.copyWith(
        fontFamily: serif,
        fontWeight: FontWeight.w700,
        height: height,
        fontStyle: fontStyle,
        letterSpacing: 0,
      );
    }

    TextStyle sansStyle(TextStyle base, {double? height, FontWeight? weight}) {
      return base.copyWith(
        fontFamily: sans,
        fontWeight: weight ?? base.fontWeight,
        height: height,
      );
    }

    final base = TrTypography.regular();
    return base.copyWith(
      displayLarge: serifStyle(
        base.displayLarge,
        height: 1.08,
      ).copyWith(fontSize: 44),
      displayMedium: serifStyle(
        base.displayMedium,
        height: 1.12,
      ).copyWith(fontSize: 36),
      headlineLarge: serifStyle(
        base.headlineLarge,
        height: 1.18,
      ).copyWith(fontSize: 30),
      headlineMedium: serifStyle(
        base.headlineMedium,
        height: 1.22,
      ).copyWith(fontSize: 24),
      headlineSmall: serifStyle(
        base.headlineSmall,
        height: 1.28,
      ).copyWith(fontSize: 20),
      titleLarge: serifStyle(
        base.titleLarge,
        height: 1.28,
      ).copyWith(fontSize: 20),
      titleMedium: sansStyle(base.titleMedium, weight: FontWeight.w600),
      titleSmall: sansStyle(base.titleSmall, weight: FontWeight.w600),
      bodyLarge: sansStyle(base.bodyLarge, height: 1.55),
      bodyMedium: sansStyle(base.bodyMedium, height: 1.5),
      bodySmall: sansStyle(base.bodySmall, height: 1.45),
      labelLarge: sansStyle(base.labelLarge, weight: FontWeight.w600),
      labelMedium: sansStyle(base.labelMedium, weight: FontWeight.w600),
      labelSmall: sansStyle(
        base.labelSmall,
        weight: FontWeight.w700,
      ).copyWith(letterSpacing: 1.2),
    );
  }

  static TrShadows _editorialShadows() {
    return TrShadows.regular().copyWith(
      sm: const BoxShadow(color: tinta, offset: Offset(2, 2), blurRadius: 0),
      md: const BoxShadow(color: tinta, offset: Offset(4, 4), blurRadius: 0),
      lg: const BoxShadow(color: tinta, offset: Offset(6, 6), blurRadius: 0),
    );
  }
}
