import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';

class BusinessColumnComponent extends ComponentDefinition {
  @override
  String get type => 'business_column';

  @override
  String get name => 'Seção (Coluna)';

  @override
  String get description => 'Agrupador vertical para componentes de negócio.';

  @override
  bool get acceptsChildren => true;

  @override
  Map<String, dynamic> get properties => {'spacing': 16.0, 'lazy': false};

  @override
  List<PropertyMeta> get propertySchema => const [
    PropertyMeta(
      key: 'spacing',
      label: 'Espaçamento',
      type: PropertyType.number,
      min: 8,
      max: 32,
      defaultValue: 16.0,
      help: 'Espaço vertical entre os componentes de negócio.',
    ),
    PropertyMeta(
      key: 'lazy',
      label: 'Lista preguiçosa',
      type: PropertyType.boolean,
      defaultValue: false,
      help: 'Constrói apenas os itens visíveis (para listas longas).',
    ),
  ];

  @override
  ComponentBuilder get builder => (context, node, children, {data}) {
    final overrides = data is Map<String, dynamic>
        ? data
        : const <String, dynamic>{};
    final p = <String, dynamic>{...node.properties, ...overrides};
    final spacing = (p['spacing'] as num?)?.toDouble() ?? 16.0;

    // Modo lista: o próprio nó vira o scrollable e só monta itens visíveis.
    if (p['lazy'] == true) {
      return ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: children.length,
        separatorBuilder: (_, _) => SizedBox(height: spacing),
        itemBuilder: (_, index) => children[index],
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1) SizedBox(height: spacing),
          ],
        ],
      ),
    );
  };
}
