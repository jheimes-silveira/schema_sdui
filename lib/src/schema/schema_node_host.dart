import 'package:flutter/material.dart';

import '../models/widget_node.dart';
import 'component_definition.dart';
import 'schema_component_controller.dart';

/// Monta [SchemaComponentController] + builder do componente.
///
/// Caminho único usado pelo [SchemaWidget] e pelo canvas do editor (vitrine),
/// evitando duplicar a lógica de ciclo de vida do motor.
class SchemaNodeHost extends StatelessWidget {
  const SchemaNodeHost({
    super.key,
    required this.node,
    required this.definition,
    required this.children,
    this.dataOverrides,
  });

  final WidgetNode node;
  final ComponentDefinition definition;
  final List<Widget> children;
  final Map<String, dynamic>? dataOverrides;

  @override
  Widget build(BuildContext context) {
    return SchemaComponentController(
      key: ValueKey(node.id),
      node: node,
      definition: definition,
      dataOverrides: dataOverrides,
      builder: (context, effectiveData) {
        return definition.builder(context, node, children, data: effectiveData);
      },
    );
  }
}
