import 'package:material_ui/material_ui.dart';

/// Mapas de strings i18n (EN/pt_BR) com fallback EN.
class AppStrings {
  static const Map<String, String> en = {
    'landing.title': 'SDUI Vitrine',
    'landing.subtitle':
        'Build interfaces from JSON schemas — explore demos in two clicks.',
    'landing.openInEditor': 'Open in editor',
    'demo.editor': 'Editor',
    'demo.reatividade': 'Reactivity',
    'demo.producao': 'Production',
    'demo.preview': 'Preview',
    'shell.events': 'Events',
    'shell.scenarios': 'Scenarios',
    'shell.theme': 'Theme',
    'shell.language': 'Language',
  };

  static const Map<String, String> ptBR = {
    'landing.title': 'Vitrine SDUI',
    'landing.subtitle': 'Construa interfaces a partir de schemas JSON — explore as demos em dois cliques.',
    'landing.openInEditor': 'Abrir no editor',
    'demo.editor': 'Editor',
    'demo.reatividade': 'Reatividade',
    'demo.producao': 'Produção',
    'demo.preview': 'Preview',
    'shell.events': 'Eventos',
    'shell.scenarios': 'Cenários',
    'shell.theme': 'Tema',
    'shell.language': 'Idioma',
  };

  static String t(Locale locale, String key) {
    final map = locale.languageCode == 'pt' ? ptBR : en;
    if (map.containsKey(key)) {
      return map[key]!;
    }
    return en[key] ?? key;
  }

  /// @deprecated Use [t] com locale explícito.
  static String lookup(String key) => t(const Locale('en'), key);
}
