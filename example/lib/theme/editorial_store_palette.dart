import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

import 'editorial_papel_theme.dart';

/// Cores e medidas da loja SDUI dentro do device, derivadas do [TrTheme] corrente.
final class EditorialStorePalette {
  EditorialStorePalette(this.ds);

  final TrTheme ds;

  static EditorialStorePalette of(BuildContext context) =>
      EditorialStorePalette(TrTheme.of(context));

  Color get ink => ds.colors.onSurface;
  Color get muted => ds.colors.onSurfaceVariant;
  Color get primary => ds.colors.primary;
  Color get onPrimary => ds.colors.onPrimary;
  Color get highlight => ds.colors.primaryContainer;
  Color get onHighlight => ds.colors.onPrimaryContainer;
  Color get line => ds.colors.outlineVariant;
  Color get outline => ds.colors.outline;
  Color get surface => ds.colors.surface;
  Color get paper => ds.colors.background;
  Color get success => ds.colors.success;
  Color get danger => ds.colors.error;
  Color get star => ds.colors.warning;
  Color get promo => EditorialPapelTheme.magentaAcessivel;

  /// Overlay quente (tinta) sobre foto do hero — legível e editorial.
  Color get heroScrim => ink.withValues(alpha: 0.72);

  Color get heroScrimLight => ink.withValues(alpha: 0.12);

  TextStyle get sectionTitle => ds.typography.headlineSmall;

  TextStyle get storeName => ds.typography.headlineSmall;

  TextStyle get eyebrow =>
      ds.typography.labelSmall.copyWith(letterSpacing: 1.1);

  double get borderWidth => ds.borderWidth;
  BorderRadius get radiusSm => ds.borderRadius.sm;
  BorderRadius get radiusMd => ds.borderRadius.md;
  BorderRadius get radiusLg => ds.borderRadius.lg;
}

extension EditorialStorePaletteContext on BuildContext {
  EditorialStorePalette get storePalette => EditorialStorePalette.of(this);
}
