import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../src/editor/schema_editor.dart';
import '../src/editor/schema_serializer.dart';
import '../state/editor_schema.dart';
import '../state/shell_navigation.dart';

/// Aba do editor integrada ao shell (estado recriável via bootstrap JSON).
///
/// Publica o schema serializado em [editorSchemaProvider] para que a aba
/// Preview renderize o mesmo conteúdo (device + JSON).
class EditorTab extends ConsumerWidget {
  const EditorTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final epoch = ref.watch(editorSessionEpochProvider);
    final bootstrap = ref.watch(editorBootstrapJsonProvider);

    final initialState = bootstrap != null
        ? SchemaSerializer.fromJson(bootstrap)
        : null;

    return SchemaEditor(
      key: ValueKey('editor-$epoch'),
      initialState: initialState,
      onSchemaChanged: (schema) {
        ref.read(editorSchemaProvider.notifier).update(schema);
      },
    );
  }
}
