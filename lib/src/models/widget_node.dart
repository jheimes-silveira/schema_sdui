import '../schema/schema_manager.dart';

/// Represents a single widget node in the canvas tree.
///
/// Each node has a type and optional children.
/// The tree structure supports nesting (e.g., a Text inside a Column).
class WidgetNode {
  WidgetNode({
    required this.id,
    required this.type,
    Map<String, dynamic>? properties,
    List<WidgetNode>? children,
    this.parentId,
  }) : properties = properties ?? {},
       children = children ?? [];

  final String id;

  /// The unique type of the component (e.g., 'container', 'text').
  final String type;

  final Map<String, dynamic> properties;
  final List<WidgetNode> children;
  final String? parentId;

  bool? _acceptsChildrenCache;

  /// Indicates whether this node can accept child drops.
  bool get canAcceptChildren {
    final cached = _acceptsChildrenCache;
    if (cached != null) return cached;
    final definition = Schemas.manager.getDefinition(type);
    if (definition == null) {
      _acceptsChildrenCache = false;
      return false;
    }
    _acceptsChildrenCache = definition.acceptsChildren;
    return definition.acceptsChildren;
  }

  /// Invalida cache de [canAcceptChildren] (ex.: após registrar novos tipos).
  void invalidateAcceptsChildrenCache() {
    _acceptsChildrenCache = null;
  }

  WidgetNode copyWith({
    String? id,
    String? type,
    Map<String, dynamic>? properties,
    List<WidgetNode>? children,
    String? parentId,
  }) {
    return WidgetNode(
      id: id ?? this.id,
      type: type ?? this.type,
      properties: properties ?? Map.from(this.properties),
      children: children ?? this.children.map((c) => c.copyWith()).toList(),
      parentId: parentId ?? this.parentId,
    );
  }

  /// Cópia profunda da subárvore.
  ///
  /// Recria cada nó com um novo mapa de propriedades e filhos copiados,
  /// reaproveitando os mesmos IDs (a identidade lógica do nó é preservada).
  /// Usada por probes de validação de layout para nunca mutar a árvore viva.
  WidgetNode deepCopy({String? parentId, bool clearParentId = false}) {
    return WidgetNode(
      id: id,
      type: type,
      properties: Map<String, dynamic>.from(properties),
      parentId: clearParentId ? null : (parentId ?? this.parentId),
      children: [for (final child in children) child.deepCopy(parentId: id)],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'properties': properties,
      'children': children.map((c) => c.toJson()).toList(),
      if (parentId != null) 'parentId': parentId,
    };
  }

  factory WidgetNode.fromJson(Map<String, dynamic> json) {
    return WidgetNode(
      id: json['id'] as String,
      type: json['type'] as String,
      properties: json['properties'] as Map<String, dynamic>? ?? {},
      children:
          (json['children'] as List<dynamic>?)
              ?.map((c) => WidgetNode.fromJson(c as Map<String, dynamic>))
              .toList() ??
          [],
      parentId: json['parentId'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WidgetNode && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'WidgetNode(id: $id, type: $type, '
      'children: ${children.length})';
}
