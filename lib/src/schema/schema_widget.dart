import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/widget_node.dart';
import 'component_definition.dart';
import 'schema_manager.dart';
import 'schema_action_scope.dart';
import 'schema_node_host.dart';

/// A widget that renders a [WidgetNode] tree using registered components.
///
/// Acts as the tree coordinator, delegating data state management
/// to the [SchemaComponentController].
class SchemaWidget extends StatelessWidget {
  const SchemaWidget({
    super.key,
    required this.node,
    this.dataOverrides,
    this.onAction,
  });

  /// The root node of the widget tree to be rendered.
  final WidgetNode node;

  /// Optional data to override or complement node state at runtime.
  final Map<String, dynamic>? dataOverrides;

  /// Callback triggered when an internal component emits an action.
  final void Function(WidgetNode node, String action, Object? data)? onAction;

  @override
  Widget build(BuildContext context) {
    final definition = Schemas.manager.getDefinition(node.type);

    if (definition == null) {
      if (kDebugMode) {
        return _UnknownComponentPlaceholder(node: node);
      }
      return const SizedBox.shrink();
    }

    final tree = _SchemaNodeSubtree(
      node: node,
      definition: definition,
      dataOverrides: dataOverrides,
      onAction: onAction,
    );

    if (SchemaActionScope.maybeOf(context) != null) {
      return tree;
    }

    return SchemaActionScope(
      bus: _SchemaActionBusDelegate(onAction),
      child: tree,
    );
  }
}

class _SchemaNodeSubtree extends StatefulWidget {
  const _SchemaNodeSubtree({
    required this.node,
    required this.definition,
    this.dataOverrides,
    this.onAction,
  });

  final WidgetNode node;
  final ComponentDefinition definition;
  final Map<String, dynamic>? dataOverrides;
  final void Function(WidgetNode node, String action, Object? data)? onAction;

  @override
  State<_SchemaNodeSubtree> createState() => _SchemaNodeSubtreeState();
}

class _SchemaNodeSubtreeState extends State<_SchemaNodeSubtree> {
  String? _childStructureKey;
  List<Widget>? _childrenWidgets;

  List<Widget> _children() {
    final key = widget.node.children.map((c) => c.id).join('|');
    if (_childStructureKey == key && _childrenWidgets != null) {
      return _childrenWidgets!;
    }
    _childStructureKey = key;
    _childrenWidgets = widget.node.children
        .map(
          (child) => SchemaWidget(
            key: ValueKey(child.id),
            node: child,
            dataOverrides: widget.dataOverrides,
            onAction: widget.onAction,
          ),
        )
        .toList(growable: false);
    return _childrenWidgets!;
  }

  @override
  void didUpdateWidget(covariant _SchemaNodeSubtree oldWidget) {
    super.didUpdateWidget(oldWidget);
    final key = widget.node.children.map((c) => c.id).join('|');
    if (key != _childStructureKey ||
        !identical(widget.dataOverrides, oldWidget.dataOverrides) ||
        widget.onAction != oldWidget.onAction) {
      _childStructureKey = null;
      _childrenWidgets = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SchemaNodeHost(
      node: widget.node,
      definition: widget.definition,
      dataOverrides: widget.dataOverrides,
      children: _children(),
    );
  }
}

/// Indicador visível quando o [node.type] não está registrado no [SchemaManager].
///
/// Exibido apenas em modo debug; em release o nó não ocupa espaço (`SizedBox.shrink`).
class _UnknownComponentPlaceholder extends StatelessWidget {
  const _UnknownComponentPlaceholder({required this.node});

  final WidgetNode node;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        border: Border.all(color: Colors.amber.shade700),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'schema_sdui: tipo não registrado "${node.type}" (id: ${node.id})',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.amber.shade900,
        ),
      ),
    );
  }
}

class _SchemaActionBusDelegate implements SchemaActionBus {
  _SchemaActionBusDelegate(this.onAction);
  final void Function(WidgetNode node, String action, Object? data)? onAction;

  @override
  void emit(WidgetNode node, String action, Object? data) {
    onAction?.call(node, action, data);
  }
}
