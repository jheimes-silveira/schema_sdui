import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../../components/device_frame.dart';
import '../../state/editor_schema.dart';
import '../../state/shell_navigation.dart';
import '../../shell/shell_destination.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/json_schema_view.dart';

/// Preview do schema montado no Editor: device à esquerda e JSON gerado à
/// direita, separados por um divisor redimensionável ([TrResizable]).
class PreviewPage extends ConsumerWidget {
  const PreviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schema = ref.watch(editorSchemaProvider);

    if (schema == null) {
      return _EmptyPreview(
        onOpenEditor: () {
          ref
              .read(shellDestinationProvider.notifier)
              .select(ShellDestination.editor);
        },
      );
    }

    final configMap = schema['config'] as Map<String, dynamic>? ?? const {};
    final rootNodesJson = schema['rootNodes'] as List<dynamic>? ?? const [];
    final config = SchemaConfig.fromJson(configMap);
    final rootNodes = rootNodesJson
        .whereType<Map<String, dynamic>>()
        .map(WidgetNode.fromJson)
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < AppBreakpoints.tablet) {
          return _buildCompact(config, rootNodes, schema);
        }
        return TrResizable(
          axis: Axis.horizontal,
          minExtents: const [AppSizes.panelMinWidth + 20, 200],
          initialRatios: const [0.58, 0.42],
          handleSemanticsLabelBuilder: (index) =>
              index == 0 ? 'Redimensionar preview e JSON' : 'Divisor',
          children: [
            _DevicePane(config: config, rootNodes: rootNodes),
            _JsonPane(schema: schema),
          ],
        );
      },
    );
  }

  Widget _buildCompact(
    SchemaConfig config,
    List<WidgetNode> rootNodes,
    Map<String, dynamic> schema,
  ) {
    return Column(
      children: [
        Expanded(
          flex: 3,
          child: _DevicePane(config: config, rootNodes: rootNodes),
        ),
        SizedBox(
          height: 240,
          child: TrResizable(
            axis: Axis.vertical,
            minExtents: const [120, 120],
            initialRatios: const [0.55, 0.45],
            children: [
              _JsonPane(schema: schema),
              _DeviceSummary(rootNodes: rootNodes),
            ],
          ),
        ),
      ],
    );
  }
}

class _DevicePane extends StatelessWidget {
  const _DevicePane({required this.config, required this.rootNodes});

  final SchemaConfig config;
  final List<WidgetNode> rootNodes;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return Material(
      color: ds.colors.surfaceContainerHighest,
      child: DeviceFrame(
        backgroundColor: config.backgroundColor,
        child: rootNodes.isEmpty
            ? Center(
                child: Text(
                  'Tela vazia.\nArraste componentes no Editor.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: ds.colors.onSurfaceVariant,
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final node in rootNodes)
                    SchemaWidget(key: ValueKey(node.id), node: node),
                ],
              ),
      ),
    );
  }
}

class _JsonPane extends StatelessWidget {
  const _JsonPane({required this.schema});

  final Map<String, dynamic> schema;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return Container(
      color: ds.colors.surface,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.data_object,
                size: 18,
                color: ds.colors.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'JSON gerado pelo Editor',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: ds.colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(child: JsonSchemaView(value: schema)),
        ],
      ),
    );
  }
}

/// Rodapé compacto com contagem de nós (fallback mobile).
class _DeviceSummary extends StatelessWidget {
  const _DeviceSummary({required this.rootNodes});

  final List<WidgetNode> rootNodes;

  int _count(WidgetNode node) =>
      1 + node.children.fold<int>(0, (sum, child) => sum + _count(child));

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    final total = rootNodes.fold<int>(0, (sum, node) => sum + _count(node));
    return Container(
      color: ds.colors.surface,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(8),
      child: Text(
        'Device: ${rootNodes.length} nó(s) raiz · $total nó(s) no total',
        style: TextStyle(fontSize: 12, color: ds.colors.onSurfaceVariant),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _EmptyPreview extends StatelessWidget {
  const _EmptyPreview({required this.onOpenEditor});

  final VoidCallback onOpenEditor;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.preview_outlined, size: 48, color: ds.colors.outline),
            const SizedBox(height: 12),
            Text(
              'Nada para pré-visualizar ainda.',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: ds.colors.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Monte a tela no Editor para ver o device e o JSON gerado aqui, '
              'lado a lado.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: ds.colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onOpenEditor,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, AppSizes.touchTarget),
              ),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Abrir no Editor'),
            ),
          ],
        ),
      ),
    );
  }
}
