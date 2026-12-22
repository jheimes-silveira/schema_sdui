import 'package:example/app_strings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CT-020 missing_pt_BR_key_uses_readable_fallback', () {
    final value = AppStrings.t(const Locale('pt', 'BR'), 'demo.inexistente');
    expect(value, isNotEmpty);
    expect(value, isNot('null'));
  });
}
