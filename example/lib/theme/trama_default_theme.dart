import 'package:flutter/material.dart';
import 'package:trama_ui/trama_ui.dart';

/// Preset anterior da vitrine ([TrTheme.light]/[TrTheme.dark] sem customização).
///
/// Mantido apenas para rollback manual — o app usa [EditorialPapelTheme] em
/// runtime. Não remover sem aprovação explícita.
abstract final class TramaDefaultTheme {
  static ThemeData light() => TrTheme.light();

  static ThemeData dark() => TrTheme.dark();
}
