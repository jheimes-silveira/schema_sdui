import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';

import '../../../drag_and_drop/editor_layout_child_list.dart';
import '../../../theme/app_tokens.dart';
import '../schema_editor_state.dart';

/// Renderiza recursivamente uma árvore [WidgetNode] no canvas.
///
/// Cada nó é renderizado como seu widget Flutter correspondente com
/// destaque de seleção e suporte a drop aninhado para widgets de layout.
///
/// É [StatefulWidget] para escutar apenas os notificadores que dizem respeito
/// a este nó ([SchemaEditorState.propertiesChanged] pelo id e
/// [SchemaEditorState.selectionChanged] quando o estado de seleção muda):
/// editar um nó ou selecionar outro reconstrói somente os nós afetados.
class CanvasNodeRenderer extends StatefulWidget {
  const CanvasNodeRenderer({
    super.key,
    required this.node,
    required this.state,
    this.index,
  });

  final WidgetNode node;
  final SchemaEditorState state;
  final int? index;

  @override
  State<CanvasNodeRenderer> createState() => _CanvasNodeRendererState();
}

class _CanvasNodeRendererState extends State<CanvasNodeRenderer> {
  late bool _isSelected;
  int _childrenRevision = -1;
  List<Widget>? _childrenCache;

  @override
  void initState() {
    super.initState();
    _isSelected = widget.state.selectedWidgetId == widget.node.id;
    widget.state.propertiesChanged.addListener(_onPropertiesChanged);
    widget.state.selectionChanged.addListener(_onSelectionChanged);
  }

  @override
  void didUpdateWidget(covariant CanvasNodeRenderer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      oldWidget.state.propertiesChanged.removeListener(_onPropertiesChanged);
      oldWidget.state.selectionChanged.removeListener(_onSelectionChanged);
      widget.state.propertiesChanged.addListener(_onPropertiesChanged);
      widget.state.selectionChanged.addListener(_onSelectionChanged);
    }
    _isSelected = widget.state.selectedWidgetId == widget.node.id;
  }

  @override
  void dispose() {
    widget.state.propertiesChanged.removeListener(_onPropertiesChanged);
    widget.state.selectionChanged.removeListener(_onSelectionChanged);
    super.dispose();
  }

  void _onPropertiesChanged() {
    if (!mounted) return;
    if (widget.state.propertiesChanged.lastNodeId == widget.node.id) {
      setState(() {});
    }
  }

  void _onSelectionChanged() {
    if (!mounted) return;
    final selected = widget.state.selectedWidgetId == widget.node.id;
    if (selected != _isSelected) {
      setState(() => _isSelected = selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final definition = Schemas.manager.getDefinition(widget.node.type);
    final acceptsChildren = definition?.acceptsChildren ?? false;

    final Widget renderedWidget = _renderNode(context);

    final Widget body = AbsorbPointer(
      absorbing: !acceptsChildren,
      child: renderedWidget,
    );

    // AnimatedContainer só quando selecionado: evita N tickers implícitos
    // na árvore em repouso.
    final Widget framed = _isSelected
        ? AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.fast),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF2196F3), width: 2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2196F3).withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: body,
          )
        : body;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          if (_isSelected) {
            widget.state.clearSelection();
          } else {
            widget.state.selectWidget(widget.node.id);
          }
        },
        child: framed,
      ),
    );
  }

  Widget _renderNode(BuildContext context) {
    final node = widget.node;
    if (node.type == 'demo_column' || node.type == 'demo_row') {
      return _DemoGroupedLayoutView(node: node, state: widget.state);
    }

    final definition = Schemas.manager.getDefinition(node.type);
    if (definition == null) {
      return Container(
        padding: const EdgeInsets.all(8),
        color: Colors.red.shade50,
        child: Text(
          'Componente desconhecido: ${node.type}',
          style: const TextStyle(color: Colors.red, fontSize: 11),
        ),
      );
    }

    final children = _childrenWidgets();

    Widget built = SchemaComponentController(
      key: ValueKey(node.id),
      node: node,
      definition: definition,
      builder: (context, effectiveData) {
        return definition.builder(context, node, children, data: effectiveData);
      },
    );

    // Se for um widget de layout que está vazio, mostra um placeholder
    if (definition.acceptsChildren && children.isEmpty) {
      built = Stack(
        alignment: Alignment.center,
        children: [
          built,
          _EmptySlot(label: definition.name),
        ],
      );
    }

    return built;
  }

  /// Filhos memoizados por revisão estrutural.
  ///
  /// Numa edição de propriedade (revisão inalterada) retorna as MESMAS
  /// instâncias de widget → o Flutter pula o rebuild das subárvores filhas.
  List<Widget> _childrenWidgets() {
    final revision = widget.state.structureRevision;
    final cached = _childrenCache;
    if (cached != null && _childrenRevision == revision) return cached;

    final children = widget.node.children
        .map((child) => CanvasNodeRenderer(node: child, state: widget.state))
        .toList();
    _childrenCache = children;
    _childrenRevision = revision;
    return children;
  }
}

// ---------------------------------------------------------------------------
// Widgets auxiliares
// ---------------------------------------------------------------------------

class _DemoGroupedLayoutView extends StatelessWidget {
  const _DemoGroupedLayoutView({required this.node, required this.state});

  final WidgetNode node;
  final SchemaEditorState state;

  bool get _isRow => node.type == 'demo_row';

  @override
  Widget build(BuildContext context) {
    final spacing = ((node.properties['spacing'] as num?)?.toDouble() ?? 8)
        .clamp(4.0, 24.0);
    final title =
        node.properties['title']?.toString() ??
        (_isRow ? 'Linha (agrupador)' : 'Coluna (agrupador)');
    final axis = _isRow ? Axis.horizontal : Axis.vertical;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFF5F9FC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF64B5F6), width: 1.2),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(
                    _isRow
                        ? Icons.view_week_outlined
                        : Icons.view_stream_outlined,
                    size: 16,
                    color: const Color(0xFF1565C0),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1565C0),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    'Solte dentro',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.blueGrey.shade600,
                    ),
                  ),
                ],
              ),
              SizedBox(height: spacing),
              EditorLayoutChildList(
                parentId: node.id,
                childNodes: node.children,
                state: state,
                axis: axis,
                nodeBuilder: (child, index) =>
                    CanvasNodeRenderer(node: child, state: state, index: index),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 40, minWidth: 60),
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.grey.shade300,
          style: BorderStyle.solid,
        ),
        borderRadius: BorderRadius.circular(6),
        color: Colors.grey.shade50,
      ),
      child: Center(
        child: Text(
          'Arraste para $label',
          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
