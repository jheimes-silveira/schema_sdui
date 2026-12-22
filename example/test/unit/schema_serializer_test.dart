import 'package:example/src/editor/schema_serializer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CT-008 from_json_rejects_malformed_structure', () {
    expect(
      () => SchemaSerializer.fromJson({
        'config': 'nao_e_mapa',
        'rootNodes': 'nao_e_lista',
      }),
      throwsFormatException,
    );
  });
}
