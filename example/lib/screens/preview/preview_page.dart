import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../../components/device_frame.dart';
import '../../state/editor_schema.dart';
import '../../state/shell_navigation.dart';
import '../../shell/shell_destination.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/editorial/editorial_section_header.dart';
import '../../widgets/json_schema_view.dart';

/// Preview do schema montado no Editor: device à esquerda e JSON gerado à
/// direita, separados por um divisor redimensionável ([TrResizable]).
class PreviewPage extends ConsumerWidget {
  const PreviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(editorSchemaProvider);
    final ds = TrTheme.of(context);

    if (snapshot == null) {
      return ColoredBox(
        color: ds.colors.background,
        child: _EmptyPreview(
          onOpenEditor: () {
            ref
                .read(shellDestinationProvider.notifier)
                .select(ShellDestination.editor);
          },
        ),
      );
    }

    final config = snapshot.config;
    final rootNodes = snapshot.rootNodes;
    final schema = snapshot.raw;

    return ColoredBox(
      color: ds.colors.background,
      child: LayoutBuilder(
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
      ),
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
                  style: ds.typography.bodyMedium.copyWith(
                    color: ds.colors.onSurfaceVariant,
                  ),
                ),
              )
            : ListView(
                padding: EdgeInsets.all(ds.spacing.md),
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
      padding: EdgeInsets.fromLTRB(
        ds.spacing.sm,
        ds.spacing.xs,
        ds.spacing.sm,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const EditorialSectionHeader(
            eyebrow: '* PREVIEW',
            titleBefore: 'JSON gerado pelo ',
            titleHighlight: 'Editor',
            showMagentaRule: false,
          ),
          SizedBox(height: ds.spacing.xxs),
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
      padding: EdgeInsets.all(ds.spacing.xs),
      child: Text(
        'Device: ${rootNodes.length} nó(s) raiz · $total nó(s) no total',
        style: ds.typography.bodySmall.copyWith(
          color: ds.colors.onSurfaceVariant,
        ),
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
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: EdgeInsets.all(ds.spacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.preview_outlined, size: 48, color: ds.colors.outline),
              SizedBox(height: ds.spacing.sm),
              EditorialSectionHeader(
                titleBefore: 'Nada para ',
                titleHighlight: 'pré-visualizar',
                titleAfter: ' ainda.',
                italicHighlight: true,
                subtitle:
                    'Monte a tela no Editor para ver o device e o JSON gerado '
                    'aqui, lado a lado.',
              ),
              SizedBox(height: ds.spacing.md),
              TrButton(
                label: 'Abrir no Editor',
                prefix: const TrIcon(TrIcons.pencil),
                variant: TrButtonVariant.primary,
                onPressed: onOpenEditor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
