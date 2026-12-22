/// ThemeController — gerencia tema claro/escuro via Riverpod (NotifierProvider, sem codegen).
///
/// Valores inválidos de modo caem em [ThemeMode.light].
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider do controlador de tema.
final themeControllerProvider = NotifierProvider<ThemeController, ThemeMode>(
  ThemeController.new,
);

class ThemeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    // Inicializa com modo do sistema (light/dark)
    return ThemeMode.light;
  }

  /// Alterna entre light e dark; valores inválidos caem em light.
  void toggleTheme() {
    final current = state;
    ThemeMode next;
    if (current == ThemeMode.light) {
      next = ThemeMode.dark;
    } else if (current == ThemeMode.dark) {
      next = ThemeMode.light;
    } else {
      // system ou qualquer outro → light
      next = ThemeMode.light;
    }
    state = next;
  }

  /// Define tema explicitamente.
  void setTheme(ThemeMode mode) {
    if (mode == ThemeMode.light ||
        mode == ThemeMode.dark ||
        mode == ThemeMode.system) {
      state = mode;
    } else {
      state = ThemeMode.light; // fallback
    }
  }
}
