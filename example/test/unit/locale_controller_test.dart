import 'package:example/app_strings.dart';
import 'package:example/state/locale_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocaleController', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('CT-001 locale_starts_pt_BR_and_toggles_en', () {
      final locale = container.read(localeControllerProvider);
      expect(locale.languageCode, 'pt');

      container.read(localeControllerProvider.notifier).toggleLocale();
      final en = container.read(localeControllerProvider);
      expect(en.languageCode, 'en');

      final headline = AppStrings.t(en, 'landing.title');
      expect(headline, isNotEmpty);
      expect(headline, AppStrings.en['landing.title']);
    });

    test('CT-002 app_strings_missing_key_returns_fallback', () {
      const key = 'chave.inexistente.nao_mapeada';
      final value = AppStrings.t(const Locale('pt', 'BR'), key);
      expect(value, key);
      expect(() => value, returnsNormally);
    });
  });
}
