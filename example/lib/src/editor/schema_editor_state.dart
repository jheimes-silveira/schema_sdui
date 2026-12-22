import 'dart:collection';

import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';
import 'package:uuid/uuid.dart';

/// Notifica mudanças de propriedades de forma granular.
///
/// Diferente de um [ValueNotifier] simples, sempre notifica (mesmo que o mesmo
/// nó mude duas vezes seguidas), carregando qual nó foi alterado e uma revisão
/// monotônica para consumidores que precisam de debounce/cache.
class NodePropertiesNotifier extends ChangeNotifier {
  String? _lastNodeId;
  int _revision = 0;

  /// Último nó cujas propriedades mudaram.
  String? get lastNodeId => _lastNodeId;

  /// Contador monotônico de mudanças.
  int get revision => _revision;

  void notifyNode(String nodeId) {
    _lastNodeId = nodeId;
    _revision++;
    notifyListeners();
  }
}

/// Central state manager for the Schema Editor.
///
/// Manages the configuration, the widget tree of the canvas, and the selection state.
/// Uses [ChangeNotifier] for reactive UI updates, além de notificadores
/// granulares ([structureChanged], [selectionChanged], [propertiesChanged])
/// para evitar rebuilds desnecessários do canvas.
class SchemaEditorState extends ChangeNotifier {
  SchemaEditorState({SchemaConfig? config, List<WidgetNode>? rootNodes})
    : _config = config ?? const SchemaConfig(),
      _rootNodes = rootNodes ?? [];

  SchemaConfig _config;

  // Notifiers para atualizações granulares
  final ChangeNotifier structureChanged = ChangeNotifier();
  final ValueNotifier<String?> selectionChanged = ValueNotifier<String?>(null);
  final NodePropertiesNotifier propertiesChanged = NodePropertiesNotifier();

  // Widget tree state
  final List<WidgetNode> _rootNodes;
  String? _selectedWidgetId;

  late final UnmodifiableListView<WidgetNode> _rootView = UnmodifiableListView(
    _rootNodes,
  );

  // Caches derivados da árvore (invalidados em toda mudança estrutural).
  Map<String, WidgetNode>? _nodeIndexCache;
  Map<String, int>? _groupDepths;
  int _structureRevision = 0;

  /// Revisão monotônica que muda a cada mutação estrutural.
  ///
  /// Consumidores (ex.: [CanvasNodeRenderer]) usam para invalidar caches de
  /// subárvore sem depender de comparação profunda.
  int get structureRevision => _structureRevision;

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------

  SchemaConfig get config => _config;

  /// Root level widget nodes on the canvas (view cacheada, sem alocação).
  List<WidgetNode> get rootNodes => _rootView;

  /// Total de nós da árvore (para telemetria/benchmarks).
  int get nodeCount => _nodeIndex.length;

  /// Busca um nó em qualquer nível da árvore (O(1) após o primeiro acesso).
  WidgetNode? findNodeById(String id) => _nodeIndex[id];

  /// ID of the currently selected widget (null if none).
  String? get selectedWidgetId => _selectedWidgetId;

  /// The currently selected widget node (null if none).
  WidgetNode? get selectedWidget {
    if (_selectedWidgetId == null) return null;
    return findNodeById(_selectedWidgetId!);
  }

  Map<String, WidgetNode> get _nodeIndex =>
      _nodeIndexCache ??= _buildIndex(_rootNodes);

  Map<String, int> get _groupDepthIndex =>
      _groupDepths ??= _buildGroupDepths(_rootNodes);

  // ---------------------------------------------------------------------------
  // Configuration Mutations
  // ---------------------------------------------------------------------------

  void updateConfig({Color? backgroundColor}) {
    _config = _config.copyWith(backgroundColor: backgroundColor);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Widget Tree Mutations
  // ---------------------------------------------------------------------------

  /// Adds a new widget of [type] to the root level of the canvas.
  void addWidgetToCanvas(String type) {
    insertRootWidget(type, _rootNodes.length);
  }

  /// Insere componente na raiz do canvas em [index] (drag-and-drop da paleta).
  void insertRootWidget(String type, int index) {
    final node = _newNode(type, parentId: null);
    if (node == null) return;
    final clamped = index.clamp(0, _rootNodes.length);
    _rootNodes.insert(clamped, node);
    _invalidateCaches();
    structureChanged.notifyListeners();
    notifyListeners();
  }

  /// Insere filho em [parentId] na posição [index].
  void insertChildWidget(String parentId, String type, int index) {
    final parent = findNodeById(parentId);
    if (parent == null || !parent.canAcceptChildren) return;
    final node = _newNode(type, parentId: parentId);
    if (node == null) return;
    final clamped = index.clamp(0, parent.children.length);
    parent.children.insert(clamped, node);
    _invalidateCaches();
    structureChanged.notifyListeners();
    notifyListeners();
  }

  WidgetNode? _newNode(String type, {required String? parentId}) {
    final definition = Schemas.manager.getDefinition(type);
    if (definition == null) return null;
    return WidgetNode(
      id: const Uuid().v4(),
      type: type,
      parentId: parentId,
      properties: definition.properties != null
          ? Map<String, dynamic>.from(definition.properties!)
          : null,
    );
  }

  /// Adds a new widget of [type] as a child of [parentId].
  void addWidgetToParent(String parentId, String type) {
    final parent = findNodeById(parentId);
    if (parent == null || !parent.canAcceptChildren) return;

    final definition = Schemas.manager.getDefinition(type);
    if (definition == null) return;

    final node = WidgetNode(
      id: const Uuid().v4(),
      type: type,
      parentId: parentId,
      properties: definition.properties != null
          ? Map<String, dynamic>.from(definition.properties!)
          : null,
    );
    parent.children.add(node);
    _invalidateCaches();
    structureChanged.notifyListeners();
    notifyListeners();
  }

  /// Removes a widget and all its children from the tree.
  void removeWidget(String widgetId) {
    final removedIds = <String>[];
    final target = findNodeById(widgetId);
    if (target != null) {
      _collectIds(target, removedIds);
    }
    if (_removeFromList(_rootNodes, widgetId)) {
      // Libera dados internos cacheados dos nós removidos (evita vazamento).
      SchemaComponentController.clearStateCacheFor(removedIds);
      if (_selectedWidgetId != null && removedIds.contains(_selectedWidgetId)) {
        _selectedWidgetId = null;
        selectionChanged.value = null;
      }
      _invalidateCaches();
      structureChanged.notifyListeners();
      notifyListeners();
    }
  }

  void _collectIds(WidgetNode node, List<String> out) {
    out.add(node.id);
    for (final child in node.children) {
      _collectIds(child, out);
    }
  }

  /// Selects a widget by its ID.
  void selectWidget(String? widgetId) {
    if (_selectedWidgetId == widgetId) return;
    _selectedWidgetId = widgetId;
    selectionChanged.value = widgetId;
    // Note: Não chamamos notifyListeners() aqui para evitar rebuild da lista inteira
  }

  /// Clears the current widget selection.
  void clearSelection() {
    if (_selectedWidgetId == null) return;
    _selectedWidgetId = null;
    selectionChanged.value = null;
    // Note: Não chamamos notifyListeners() aqui para evitar rebuild da lista inteira
  }

  /// Indica se [candidateDescendantId] está dentro da subárvore de [ancestorId].
  bool isDescendantOf(String candidateDescendantId, String ancestorId) {
    final ancestor = findNodeById(ancestorId);
    if (ancestor == null) return false;
    return _containsNode(ancestor, candidateDescendantId);
  }

  bool _containsNode(WidgetNode node, String id) {
    if (node.id == id) return true;
    for (final child in node.children) {
      if (_containsNode(child, id)) return true;
    }
    return false;
  }

  /// Profundidade (1-based) de agrupadores no caminho raiz → [nodeId].
  ///
  /// O(1): calculada uma vez por mudança estrutural e cacheada.
  int groupDepthOf(String nodeId) => _groupDepthIndex[nodeId] ?? 0;

  /// Move um nó para [newIndex], opcionalmente sob [newParentId].
  ///
  /// Retorna `false` sem mutar a árvore quando o destino é inválido
  /// (pai inexistente, pai que não aceita filhos ou ciclo).
  bool moveWidget(String widgetId, int newIndex, {String? newParentId}) {
    final node = findNodeById(widgetId);
    if (node == null) return false;
    if (node.id == newParentId) return false;
    if (newParentId != null && isDescendantOf(newParentId, widgetId)) {
      return false;
    }

    WidgetNode? newParent;
    if (newParentId != null) {
      newParent = findNodeById(newParentId);
      if (newParent == null || !newParent.canAcceptChildren) return false;
    }

    // Remove from current location
    if (!_removeFromList(_rootNodes, widgetId)) return false;

    // Reatribui parentId do nó movido (e mantém os filhos ligados a ele).
    final moved = WidgetNode(
      id: node.id,
      type: node.type,
      properties: Map<String, dynamic>.from(node.properties),
      children: node.children,
      parentId: newParentId,
    );

    if (newParent == null) {
      final clampedIndex = newIndex.clamp(0, _rootNodes.length);
      _rootNodes.insert(clampedIndex, moved);
    } else {
      final clampedIndex = newIndex.clamp(0, newParent.children.length);
      newParent.children.insert(clampedIndex, moved);
    }
    _invalidateCaches();
    structureChanged.notifyListeners();
    notifyListeners();
    return true;
  }

  /// Updates the properties of a widget.
  ///
  /// Notifica apenas [propertiesChanged] (com o id do nó), evitando rebuild
  /// do canvas inteiro. O nó afetado escuta e se reconstrói sozinho.
  void updateWidgetProperties(
    String widgetId,
    Map<String, dynamic> properties,
  ) {
    final node = findNodeById(widgetId);
    if (node == null) return;

    node.properties.addAll(properties);
    propertiesChanged.notifyNode(widgetId);
  }

  /// Reorders widgets within the same parent or at the root level.
  void reorderWidgets(int oldIndex, int newIndex, {String? parentId}) {
    // Ajuste padrão do ReorderableListView
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }

    if (oldIndex == newIndex) return;

    List<WidgetNode> targetList;
    if (parentId == null) {
      targetList = _rootNodes;
    } else {
      final parent = findNodeById(parentId);
      if (parent == null) return;
      targetList = parent.children;
    }

    if (oldIndex >= 0 && oldIndex < targetList.length) {
      final node = targetList.removeAt(oldIndex);
      final clampedIndex = newIndex.clamp(0, targetList.length);
      targetList.insert(clampedIndex, node);

      _invalidateCaches();
      // Importante: notifyListeners disparado após a mutação completa
      structureChanged.notifyListeners();
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Schema Serialization
  // ---------------------------------------------------------------------------

  Map<String, dynamic> toSchema() {
    return {
      'config': _config.toJson(),
      'rootNodes': _rootNodes.map((node) => node.toJson()).toList(),
    };
  }

  @override
  void dispose() {
    structureChanged.dispose();
    selectionChanged.dispose();
    propertiesChanged.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Private Helpers
  // ---------------------------------------------------------------------------

  void _invalidateCaches() {
    _nodeIndexCache = null;
    _groupDepths = null;
    _structureRevision++;
  }

  Map<String, WidgetNode> _buildIndex(List<WidgetNode> nodes) {
    final index = <String, WidgetNode>{};
    void visit(WidgetNode node) {
      index[node.id] = node;
      for (final child in node.children) {
        visit(child);
      }
    }

    for (final node in nodes) {
      visit(node);
    }
    return index;
  }

  Map<String, int> _buildGroupDepths(List<WidgetNode> nodes) {
    final depths = <String, int>{};
    void visit(WidgetNode node, int parentGroupDepth) {
      final depth = parentGroupDepth + (node.canAcceptChildren ? 1 : 0);
      depths[node.id] = depth;
      for (final child in node.children) {
        visit(child, depth);
      }
    }

    for (final node in nodes) {
      visit(node, 0);
    }
    return depths;
  }

  /// Recursively removes a node by ID from the tree.
  bool _removeFromList(List<WidgetNode> nodes, String id) {
    for (var i = 0; i < nodes.length; i++) {
      if (nodes[i].id == id) {
        nodes.removeAt(i);
        return true;
      }
      if (_removeFromList(nodes[i].children, id)) return true;
    }
    return false;
  }
}
