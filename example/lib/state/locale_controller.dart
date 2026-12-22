/// LocaleController — gerencia idioma (EN/pt_BR) via Riverpod.
///
/// Chave ausente → fallback EN; modo inválido → light.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider do controlador de idioma.
final localeControllerProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    // Inicializa com idioma padrão (EN)
    return const Locale('pt', 'BR');
  }

  /// Alterna idioma entre EN e pt_BR.
  void toggleLocale() {
    final current = state;
    final next = current.languageCode == 'en'
        ? const Locale('pt', 'BR')
        : const Locale('en');
    state = next;
  }

  /// Define idioma explicitamente.
  void setLocale(Locale locale) {
    if (locale.languageCode == 'en' || locale.languageCode == 'pt') {
      state = locale;
    } else {
      state = const Locale('en');
    }
  }
}
