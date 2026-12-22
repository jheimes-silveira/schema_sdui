import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';

/// Paleta do editor: blocos simples + coluna/linha (agrupadores), sem listas.

class DemoContainerComponent extends ComponentDefinition {
  @override
  String get type => 'demo_container';
  @override
  String get name => 'Container';
  @override
  String get description => 'Bloco com cor de fundo';
  @override
  bool get acceptsChildren => false;
  @override
  Map<String, dynamic> get properties => {
    'label': 'Área',
    'color': 'blue',
    'height': 64.0,
  };
  @override
  List<PropertyMeta> get propertySchema => const [
    PropertyMeta(
      key: 'label',
      label: 'Texto',
      help: 'Texto exibido dentro do bloco.',
    ),
    PropertyMeta(
      key: 'color',
      label: 'Cor de fundo',
      type: PropertyType.choice,
      options: ['blue', 'green', 'orange', 'purple', 'grey', 'red'],
      defaultValue: 'blue',
    ),
    PropertyMeta(
      key: 'height',
      label: 'Altura',
      type: PropertyType.number,
      min: 48,
      max: 120,
      defaultValue: 64.0,
      help: 'Entre 48 e 120 px.',
    ),
  ];
  @override
  ComponentBuilder get builder => (context, node, children, {data}) {
    final p = _props(node, data);
    final h = ((p['height'] as num?)?.toDouble() ?? 64).clamp(48.0, 120.0);
    return _WidthLimiter(
      child: Container(
        height: h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _paletteColor(p['color']),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black12),
        ),
        child: Text(
          p['label']?.toString() ?? 'Área',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  };
}

class DemoButtonComponent extends ComponentDefinition {
  @override
  String get type => 'demo_button';
  @override
  String get name => 'Botão';
  @override
  String get description => 'Botão de ação';
  @override
  bool get acceptsChildren => false;
  @override
  Map<String, dynamic> get properties => {'label': 'Confirmar'};
  @override
  List<PropertyMeta> get propertySchema => const [
    PropertyMeta(key: 'label', label: 'Texto do botão'),
  ];
  @override
  ComponentBuilder get builder => (context, node, children, {data}) {
    final p = _props(node, data);
    return _WidthLimiter(
      child: Align(
        alignment: Alignment.centerLeft,
        child: FilledButton(
          onPressed: () {},
          style: FilledButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          ),
          child: Text(p['label']?.toString() ?? 'Botão'),
        ),
      ),
    );
  };
}

class DemoInputComponent extends ComponentDefinition {
  @override
  String get type => 'demo_input';
  @override
  String get name => 'Input';
  @override
  String get description => 'Campo de texto';
  @override
  bool get acceptsChildren => false;
  @override
  Map<String, dynamic> get properties => {
    'label': 'E-mail',
    'hint': 'nome@exemplo.com',
  };
  @override
  List<PropertyMeta> get propertySchema => const [
    PropertyMeta(key: 'label', label: 'Rótulo'),
    PropertyMeta(key: 'hint', label: 'Texto de ajuda'),
  ];
  @override
  ComponentBuilder get builder => (context, node, children, {data}) {
    final p = _props(node, data);
    return _WidthLimiter(
      child: TextField(
        decoration: InputDecoration(
          labelText: p['label']?.toString() ?? 'Campo',
          hintText: p['hint']?.toString(),
          isDense: true,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  };
}

class DemoColumnComponent extends ComponentDefinition {
  @override
  String get type => 'demo_column';
  @override
  String get name => 'Coluna';
  @override
  String get description => 'Agrupa componentes na vertical';
  @override
  bool get acceptsChildren => true;
  @override
  Map<String, dynamic> get properties => {
    'title': 'Coluna (agrupador)',
    'spacing': 8.0,
  };
  @override
  List<PropertyMeta> get propertySchema => const [
    PropertyMeta(key: 'title', label: 'Título do agrupador'),
    PropertyMeta(
      key: 'spacing',
      label: 'Espaçamento',
      type: PropertyType.number,
      min: 4,
      max: 24,
      defaultValue: 8.0,
      help: 'Espaço vertical entre os filhos (4 a 24 px).',
    ),
  ];
  @override
  ComponentBuilder get builder => (context, node, children, {data}) {
    final p = _props(node, data);
    final spacing = ((p['spacing'] as num?)?.toDouble() ?? 8).clamp(4.0, 24.0);
    return _WidthLimiter(
      child: _DemoLayoutPreview(
        title: p['title']?.toString() ?? 'Coluna (agrupador)',
        horizontal: false,
        spacing: spacing,
        children: children,
      ),
    );
  };
}

class DemoRowComponent extends ComponentDefinition {
  @override
  String get type => 'demo_row';
  @override
  String get name => 'Linha';
  @override
  String get description => 'Agrupa componentes na horizontal';
  @override
  bool get acceptsChildren => true;
  @override
  Map<String, dynamic> get properties => {
    'title': 'Linha (agrupador)',
    'spacing': 8.0,
  };
  @override
  List<PropertyMeta> get propertySchema => const [
    PropertyMeta(key: 'title', label: 'Título do agrupador'),
    PropertyMeta(
      key: 'spacing',
      label: 'Espaçamento',
      type: PropertyType.number,
      min: 4,
      max: 24,
      defaultValue: 8.0,
      help: 'Espaço horizontal entre os filhos (4 a 24 px).',
    ),
  ];
  @override
  ComponentBuilder get builder => (context, node, children, {data}) {
    final p = _props(node, data);
    final spacing = ((p['spacing'] as num?)?.toDouble() ?? 8).clamp(4.0, 24.0);
    return _WidthLimiter(
      child: _DemoLayoutPreview(
        title: p['title']?.toString() ?? 'Linha (agrupador)',
        horizontal: true,
        spacing: spacing,
        children: children,
      ),
    );
  };
}

class DemoTileComponent extends ComponentDefinition {
  @override
  String get type => 'demo_tile';
  @override
  String get name => 'Tile';
  @override
  String get description => 'Linha única (não é lista)';
  @override
  bool get acceptsChildren => false;
  @override
  Map<String, dynamic> get properties => {
    'title': 'Item',
    'subtitle': 'Descrição curta',
  };
  @override
  List<PropertyMeta> get propertySchema => const [
    PropertyMeta(key: 'title', label: 'Título'),
    PropertyMeta(key: 'subtitle', label: 'Descrição'),
  ];
  @override
  ComponentBuilder get builder => (context, node, children, {data}) {
    final p = _props(node, data);
    return _WidthLimiter(
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Colors.black12),
        ),
        child: ListTile(
          dense: true,
          visualDensity: VisualDensity.compact,
          leading: const CircleAvatar(
            radius: 16,
            child: Icon(Icons.layers_outlined, size: 18),
          ),
          title: Text(
            p['title']?.toString() ?? 'Item',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            p['subtitle']?.toString() ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  };
}

Color _paletteColor(Object? value) {
  return switch (value?.toString().toLowerCase()) {
    'green' => Colors.green.shade100,
    'orange' => Colors.orange.shade100,
    'purple' => Colors.purple.shade100,
    'grey' || 'gray' => Colors.grey.shade200,
    'red' => Colors.red.shade100,
    _ => Colors.blue.shade100,
  };
}

Map<String, dynamic> _props(WidgetNode node, Object? data) {
  if (data is Map<String, dynamic> && data.isNotEmpty) {
    return data;
  }
  return node.properties;
}

class _DemoLayoutPreview extends StatelessWidget {
  const _DemoLayoutPreview({
    required this.title,
    required this.horizontal,
    required this.spacing,
    required this.children,
  });

  final String title;
  final bool horizontal;
  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final body = horizontal
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _withSpacing(children, spacing, horizontal: true),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _withSpacing(children, spacing, horizontal: false),
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F9FC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF64B5F6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1565C0),
              ),
            ),
            SizedBox(height: spacing),
            body,
          ],
        ),
      ),
    );
  }
}

List<Widget> _withSpacing(
  List<Widget> items,
  double spacing, {
  required bool horizontal,
}) {
  if (items.isEmpty) return items;
  final out = <Widget>[];
  for (var i = 0; i < items.length; i++) {
    out.add(horizontal ? Expanded(child: items[i]) : items[i]);
    if (i < items.length - 1) {
      out.add(
        horizontal ? SizedBox(width: spacing) : SizedBox(height: spacing),
      );
    }
  }
  return out;
}

class _WidthLimiter extends StatelessWidget {
  const _WidthLimiter({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: double.infinity),
        child: child,
      ),
    );
  }
}

/// Tipos permitidos na paleta do editor (sem listas).
const editorPaletteTypes = <String>{
  'demo_container',
  'demo_button',
  'demo_input',
  'demo_tile',
  'demo_column',
  'demo_row',
};

List<ComponentDefinition>? _editorPaletteCache;
int _editorPaletteCacheKey = -1;

/// Definições da paleta do editor, cacheadas.
///
/// A lista é recomputada apenas quando o número de componentes registrados
/// muda (registro em runtime), evitando filter+sort a cada rebuild da paleta.
List<ComponentDefinition> definitionsForEditorPalette() {
  final all = Schemas.manager.getAllDefinitions();
  if (_editorPaletteCache != null && _editorPaletteCacheKey == all.length) {
    return _editorPaletteCache!;
  }
  final filtered =
      all.where((d) => editorPaletteTypes.contains(d.type)).toList()
        ..sort((a, b) => a.name.compareTo(b.name));
  _editorPaletteCache = filtered;
  _editorPaletteCacheKey = all.length;
  return filtered;
}
