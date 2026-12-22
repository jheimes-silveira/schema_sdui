import 'package:example/state/theme_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  test('CT-003 theme_toggles_light_dark_light', () {
    container.read(themeControllerProvider.notifier).setTheme(ThemeMode.light);
    container.read(themeControllerProvider.notifier).toggleTheme();
    expect(container.read(themeControllerProvider), ThemeMode.dark);
    container.read(themeControllerProvider.notifier).toggleTheme();
    expect(container.read(themeControllerProvider), ThemeMode.light);
  });

  test('CT-004 theme_invalid_value_falls_back_to_light', () {
    container.read(themeControllerProvider.notifier).setTheme(ThemeMode.light);
    // API pública só aceita enum válido; system cai em light no próximo toggle
    container.read(themeControllerProvider.notifier).setTheme(ThemeMode.system);
    container.read(themeControllerProvider.notifier).toggleTheme();
    expect(container.read(themeControllerProvider), ThemeMode.light);
  });
}
