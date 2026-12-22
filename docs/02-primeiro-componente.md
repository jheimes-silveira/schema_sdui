# 02 — Primeiro componente

Use o pacote **[schema_sdui no pub.dev](https://pub.dev/packages/schema_sdui)**. Para a vitrine completa, abra a [live demo](https://schema-sdui-demo.web.app) ou o app `example/` do repositório.

## 1. Dependências

```bash
flutter pub add schema_sdui material_ui
```

```yaml
dependencies:
  flutter:
    sdk: flutter
  schema_sdui: ^0.2.0
  material_ui: ^1.14.0
```

> No monorepo deste repositório, o `example/` usa `path: ../` para apontar para o código em desenvolvimento — isso é só para contribuidores, não para apps em produção.

## 2. Componente

```dart
import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';

class HelloTextComponent extends ComponentDefinition {
  @override
  String get type => 'hello_text';

  @override
  String get name => 'Hello';

  @override
  String get description => 'Texto de saudação';

  @override
  bool get acceptsChildren => false;

  @override
  Map<String, dynamic> get properties => {'text': 'Olá, SDUI!'};

  @override
  List<PropertyMeta> get propertySchema => const [
        PropertyMeta(key: 'text', label: 'Texto'),
      ];

  @override
  ComponentBuilder get builder => (context, node, children, {data}) {
        final map = data is Map<String, dynamic>
            ? data
            : node.properties;
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            map['text']?.toString() ?? '',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        );
      };
}
```

## 3. Schema e main

```dart
class AppSchema implements Schema {
  @override
  void components(SchemaManager manager) {
    manager.registerComponent(HelloTextComponent());
  }
}

void main() {
  Schemas.load(AppSchema());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final node = WidgetNode.fromJson({
      'id': 'greeting',
      'type': 'hello_text',
      'properties': {'text': 'Bem-vindo ao SDUI'},
      'children': [],
    });

    return MaterialApp(
      home: Scaffold(
        body: SafeArea(child: SchemaWidget(node: node)),
      ),
    );
  }
}
```

## 4. Checklist para novos componentes

1. Defina `type` único em **snake_case**.  
2. `acceptsChildren` correto para layouts (coluna, linha).  
3. `properties` + `propertySchema` se for usar o editor da vitrine.  
4. No `builder`, leia `data` (estado) e `node.properties` (JSON).  
5. Opcional: `onInit` / `onDispose` / `onReceiveAction`.  
6. Registre em `Schema.components`.  
7. Consulte a API em [pub.dev/documentation/schema_sdui](https://pub.dev/documentation/schema_sdui/latest/) e os exemplos em [`custom_app_schema.dart`](../example/lib/components/custom_app_schema.dart).

Próximo: [03 — Árvore, IDs e chaves](03-arvore-json-ids.md).