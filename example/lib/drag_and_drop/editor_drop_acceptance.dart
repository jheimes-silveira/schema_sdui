import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';

import '../src/editor/canvas/canvas_node_renderer.dart';
import '../src/editor/schema_editor_state.dart';
import 'editor_drag_data.dart';

/// Limite de agrupadores aninhados (Coluna dentro de Coluna dentro de ...).
///
/// Acima disso o layout fica frágil e caro de validar; rejeitamos o drop com
/// uma mensagem explicativa em vez de arriscar travamentos.
const int kMaxGroupNestingDepth = 4;

/// Tamanho do conteúdo do device, publicado por [PhonePreview] para que a
/// validação de drop monte o probe nas mesmas restrições reais do preview.
class EditorDeviceViewport extends InheritedWidget {
  const EditorDeviceViewport({
    super.key,
    required this.size,
    required super.child,
  });

  final Size size;

  static Size? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<EditorDeviceViewport>()
        ?.size;
  }

  @override
  bool updateShouldNotify(EditorDeviceViewport oldWidget) =>
      oldWidget.size != size;
}

enum EditorDropRejectionKind {
  unknownComponent,
  structural,
  nesting,
  cycle,
  layout,
  overflow,
  generic,
}

/// Resultado da validação antes de aplicar um drop no device.
sealed class EditorDropAcceptanceResult {
  const EditorDropAcceptanceResult();
}

final class EditorDropAccepted extends EditorDropAcceptanceResult {
  const EditorDropAccepted();
}

final class EditorDropRejected extends EditorDropAcceptanceResult {
  const EditorDropRejected(
    this.message, {
    this.title = 'Não foi possível adicionar este componente',
    this.suggestion,
    this.kind = EditorDropRejectionKind.generic,
  });

  /// Explicação amigável do porquê o drop foi recusado.
  final String message;

  /// Título curto exibido no feedback.
  final String title;

  /// Orientação de como resolver o problema.
  final String? suggestion;

  final EditorDropRejectionKind kind;

  String get fullMessage =>
      suggestion == null ? message : '$message\n$suggestion';
}

/// Valida inserção/movimento (estrutura + montagem de layout) antes de mutar
/// o canvas, sem nunca alterar a árvore viva.
class EditorDropAcceptance {
  const EditorDropAcceptance._();

  static const _probeSize = Size(360, 640);

  static const _layoutProbeCacheMax = 48;

  static final Map<String, EditorDropRejected?> _layoutProbeCache = {};

  /// Checagem síncrona para [DragTarget.onWillAcceptWithDetails].
  static bool willAcceptPaletteDrop(
    SchemaEditorState state,
    PaletteDragData data,
    int insertIndex, {
    String? parentId,
  }) {
    return validateStructural(state, data.componentType, parentId: parentId) ==
        null;
  }

  /// Checagem síncrona para reordenação/movimento de um nó já no canvas.
  static bool willAcceptCanvasReorder(
    SchemaEditorState state,
    CanvasReorderDragData data, {
    String? parentId,
  }) {
    return validateReorder(state, data.nodeId, parentId: parentId) == null;
  }

  /// Regras de árvore (tipo registrado, pai aceita filhos, limite de aninhamento).
  static String? validateStructural(
    SchemaEditorState state,
    String componentType, {
    String? parentId,
  }) {
    final definition = Schemas.manager.getDefinition(componentType);
    if (definition == null) {
      return 'Componente desconhecido: $componentType';
    }
    if (parentId == null) return null;

    final parent = state.findNodeById(parentId);
    if (parent == null) {
      return 'Agrupador não encontrado.';
    }
    if (!parent.canAcceptChildren) {
      return 'Este bloco não aceita componentes internos.';
    }

    // Profundidade: pai + (eventual filho agrupador) não pode estourar o limite.
    final parentDepth = groupDepthOf(state, parentId);
    final addsGroup = definition.acceptsChildren ? 1 : 0;
    if (parentDepth + addsGroup > kMaxGroupNestingDepth) {
      return 'Limite de agrupamentos aninhados ($kMaxGroupNestingDepth níveis) '
          'atingido.';
    }
    return null;
  }

  /// Regras para mover um nó existente para dentro de [parentId] (ou raiz).
  static String? validateReorder(
    SchemaEditorState state,
    String nodeId, {
    String? parentId,
  }) {
    final node = state.findNodeById(nodeId);
    if (node == null) {
      return 'O componente selecionado não existe mais no canvas.';
    }
    if (parentId == null) return null;
    if (parentId == nodeId) {
      return 'Não é possível colocar um agrupador dentro dele mesmo.';
    }
    if (state.isDescendantOf(parentId, nodeId)) {
      return 'Não é possível mover um agrupador para dentro de um dos seus '
          'próprios filhos.';
    }
    final parent = state.findNodeById(parentId);
    if (parent == null) return 'Agrupador não encontrado.';
    if (!parent.canAcceptChildren) {
      return 'Este bloco não aceita componentes internos.';
    }

    final parentDepth = groupDepthOf(state, parentId);
    final subtreeGroupDepth = maxGroupDepthOf(node);
    // A profundidade resultante é a do pai + a profundidade de agrupadores
    // da subárvore movida (que já inclui o próprio nó, se for agrupador).
    if (parentDepth + subtreeGroupDepth > kMaxGroupNestingDepth) {
      return 'Limite de agrupamentos aninhados ($kMaxGroupNestingDepth níveis) '
          'atingido.';
    }
    return null;
  }

  /// Profundidade (1-based) de agrupadores no caminho raiz → [nodeId].
  ///
  /// Delegado ao estado, que mantém o cálculo cacheado por mudança estrutural.
  static int groupDepthOf(SchemaEditorState state, String nodeId) {
    return state.groupDepthOf(nodeId);
  }

  /// Maior profundidade de agrupadores a partir de [node] (incluindo-o se for).
  static int maxGroupDepthOf(WidgetNode node) {
    if (!node.canAcceptChildren) return 0;
    var deepestChild = 0;
    for (final child in node.children) {
      final d = maxGroupDepthOf(child);
      if (d > deepestChild) deepestChild = d;
    }
    return 1 + deepestChild;
  }

  /// Valida qualquer drop (paleta ou reordenação/movimento).
  static Future<EditorDropAcceptanceResult> evaluateDrop(
    BuildContext context,
    SchemaEditorState state,
    EditorDragData data,
    int insertIndex, {
    String? parentId,
  }) async {
    switch (data) {
      case PaletteDragData(:final componentType):
        return _evaluatePalette(
          context,
          state,
          componentType,
          insertIndex,
          parentId: parentId,
        );
      case CanvasReorderDragData(
        :final nodeId,
        :final fromIndex,
        :final fromParentId,
      ):
        final structural = validateReorder(state, nodeId, parentId: parentId);
        if (structural != null) {
          return _structuralRejection(state, structural, parentId: parentId);
        }
        final probe = _probeStateForReorder(
          state,
          nodeId,
          fromIndex,
          fromParentId,
          insertIndex,
          parentId,
        );
        if (probe == null) {
          return const EditorDropRejected(
            'Não foi possível preparar o componente para o canvas.',
          );
        }
        final layoutKey =
            '${state.structureRevision}|r|$nodeId|$insertIndex|${parentId ?? "root"}';
        final layoutError =
            await _probeLayoutMountCached(context, probe, layoutKey);
        if (layoutError != null) return layoutError;
        return const EditorDropAccepted();
    }
  }

  static Future<EditorDropRejected?> _probeLayoutMountCached(
    BuildContext context,
    SchemaEditorState probeState,
    String cacheKey,
  ) async {
    if (_layoutProbeCache.containsKey(cacheKey)) {
      return _layoutProbeCache[cacheKey];
    }
    final result = await _probeLayoutMount(context, probeState);
    if (_layoutProbeCache.length >= _layoutProbeCacheMax) {
      _layoutProbeCache.remove(_layoutProbeCache.keys.first);
    }
    _layoutProbeCache[cacheKey] = result;
    return result;
  }

  /// Valida estrutura e faz um frame offscreen para detectar erro de layout.
  static Future<EditorDropAcceptanceResult> evaluatePaletteDrop(
    BuildContext context,
    SchemaEditorState state,
    PaletteDragData data,
    int insertIndex, {
    String? parentId,
  }) {
    return evaluateDrop(context, state, data, insertIndex, parentId: parentId);
  }

  static Future<EditorDropAcceptanceResult> _evaluatePalette(
    BuildContext context,
    SchemaEditorState state,
    String componentType,
    int insertIndex, {
    String? parentId,
  }) async {
    final structural = validateStructural(
      state,
      componentType,
      parentId: parentId,
    );
    if (structural != null) {
      return _structuralRejection(state, structural, parentId: parentId);
    }

    final probe = _probeState(state, componentType, insertIndex, parentId);
    if (probe == null) {
      return const EditorDropRejected(
        'Não foi possível preparar o componente para o canvas.',
      );
    }

    final layoutKey =
        '${state.structureRevision}|p|$componentType|$insertIndex|${parentId ?? "root"}';
    final layoutError = await _probeLayoutMountCached(context, probe, layoutKey);
    if (layoutError != null) return layoutError;
    return const EditorDropAccepted();
  }

  static EditorDropRejected _structuralRejection(
    SchemaEditorState state,
    String rawMessage, {
    String? parentId,
  }) {
    final parent = parentId == null ? null : state.findNodeById(parentId);
    final parentName = parent == null
        ? 'este bloco'
        : (Schemas.manager.getDefinition(parent.type)?.name ?? parent.type);

    if (rawMessage.contains('não aceita')) {
      return EditorDropRejected(
        'O componente "$parentName" não aceita componentes internos.',
        title: 'Este bloco não é um agrupador',
        suggestion: 'Solte o componente fora dele, ou use uma Coluna/Linha para agrupar.',
        kind: EditorDropRejectionKind.structural,
      );
    }
    if (rawMessage.contains('Limite de agrupamentos')) {
      return EditorDropRejected(
        rawMessage,
        title: 'Muitos agrupamentos aninhados',
        suggestion:
            'Achate a estrutura: mova componentes para fora de um dos agrupadores '
            'internos ou use menos níveis de Coluna/Linha.',
        kind: EditorDropRejectionKind.nesting,
      );
    }
    if (rawMessage.contains('dentro dele mesmo') ||
        rawMessage.contains('próprios filhos')) {
      return EditorDropRejected(
        rawMessage,
        title: 'Movimento inválido',
        suggestion: 'Mova o agrupador para fora da própria subárvore antes de soltá-lo.',
        kind: EditorDropRejectionKind.cycle,
      );
    }
    if (rawMessage.contains('desconhecido')) {
      return EditorDropRejected(
        rawMessage,
        title: 'Componente desconhecido',
        suggestion:
            'Verifique se o componente está registrado no SchemaManager.',
        kind: EditorDropRejectionKind.unknownComponent,
      );
    }
    if (rawMessage.contains('não existe mais')) {
      return EditorDropRejected(
        rawMessage,
        title: 'Componente não encontrado',
        suggestion: 'Atualize o canvas e tente novamente.',
        kind: EditorDropRejectionKind.structural,
      );
    }
    return EditorDropRejected(
      rawMessage,
      title: 'Não foi possível adicionar este componente',
      suggestion: 'Escolha outro agrupador ou posição.',
      kind: EditorDropRejectionKind.structural,
    );
  }

  /// Feedback amigável e informativo (título + motivo + sugestão).
  static void showRejectedSnackBar(
    BuildContext context,
    String message, {
    String? title,
    String? suggestion,
    EditorDropRejectionKind kind = EditorDropRejectionKind.generic,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    final isOverflow = kind == EditorDropRejectionKind.overflow;
    final isLayout = kind == EditorDropRejectionKind.layout;
    final accent = isOverflow || isLayout
        ? const Color(0xFFEF6C00)
        : const Color(0xFFC62828);
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: accent,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 7),
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(Icons.info_outline, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null)
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  Text(
                    message,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  if (suggestion != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      suggestion,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        action: SnackBarAction(
          label: 'Entendi',
          textColor: Colors.white,
          onPressed: () => messenger.hideCurrentSnackBar(),
        ),
      ),
    );
  }

  static void showRejection(
    BuildContext context,
    EditorDropRejected rejection,
  ) {
    showRejectedSnackBar(
      context,
      rejection.message,
      title: rejection.title,
      suggestion: rejection.suggestion,
      kind: rejection.kind,
    );
  }

  static SchemaEditorState? _probeState(
    SchemaEditorState state,
    String componentType,
    int insertIndex,
    String? parentId,
  ) {
    final probe = _deepClone(state);

    if (parentId == null) {
      final before = probe.rootNodes.length;
      probe.insertRootWidget(componentType, insertIndex);
      if (probe.rootNodes.length == before) return null;
      return probe;
    }

    final parentBefore = probe.findNodeById(parentId);
    if (parentBefore == null) return null;
    final beforeChildren = parentBefore.children.length;
    probe.insertChildWidget(parentId, componentType, insertIndex);
    final parentAfter = probe.findNodeById(parentId);
    if (parentAfter == null || parentAfter.children.length == beforeChildren) {
      return null;
    }
    return probe;
  }

  static SchemaEditorState? _probeStateForReorder(
    SchemaEditorState state,
    String nodeId,
    int fromIndex,
    String? fromParentId,
    int insertIndex,
    String? parentId,
  ) {
    final probe = _deepClone(state);
    if (fromParentId == parentId) {
      final before = _snapshotOrder(probe, parentId);
      probe.reorderWidgets(fromIndex, insertIndex, parentId: parentId);
      // Reordenação no mesmo slot pode ser no-op; ainda assim é válida.
      final after = _snapshotOrder(probe, parentId);
      if (before.length != after.length) return null;
      return probe;
    }
    final moved = probe.moveWidget(nodeId, insertIndex, newParentId: parentId);
    if (!moved) return null;
    return probe;
  }

  static List<String> _snapshotOrder(
    SchemaEditorState probe,
    String? parentId,
  ) {
    if (parentId == null) {
      return probe.rootNodes.map((n) => n.id).toList();
    }
    return probe.findNodeById(parentId)?.children.map((n) => n.id).toList() ??
        const [];
  }

  static SchemaEditorState _deepClone(SchemaEditorState state) {
    return SchemaEditorState(
      config: state.config,
      rootNodes: [for (final n in state.rootNodes) n.deepCopy()],
    );
  }

  static Future<EditorDropRejected?> _probeLayoutMount(
    BuildContext context,
    SchemaEditorState probeState,
  ) async {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      return null;
    }

    final viewport = EditorDeviceViewport.maybeOf(context);
    final probeSize =
        (viewport != null &&
            viewport.width.isFinite &&
            viewport.height.isFinite &&
            viewport.width >= 80 &&
            viewport.height >= 80)
        ? viewport
        : _probeSize;

    Object? captured;
    final previousOnError = FlutterError.onError;
    // Não repassa ao handler anterior: o erro é esperado e será convertido em
    // mensagem amigável. Sem isso, o probe derrubaria/registraria exceção em
    // testes e no console.
    FlutterError.onError = (details) {
      captured ??= details.exception;
    };

    final previousPresenter = ErrorWidget.builder;
    ErrorWidget.builder = (details) {
      captured ??= details.exception;
      return ErrorWidget(details);
    };

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) {
        return Positioned(
          left: -30000,
          top: 0,
          width: probeSize.width,
          height: probeSize.height,
          child: MediaQuery(
            data: MediaQueryData(size: probeSize),
            child: Material(
              child: SizedBox.fromSize(
                size: probeSize,
                // Renderer enxuto: exercita a mesma árvore de componentes e
                // constraints do device, sem slots de drop/Draggable.
                child: ListView(
                  padding: const EdgeInsets.all(8),
                  children: [
                    for (final node in probeState.rootNodes)
                      CanvasNodeRenderer(node: node, state: probeState),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(entry);
    try {
      await WidgetsBinding.instance.endOfFrame;
      await WidgetsBinding.instance.endOfFrame;
    } catch (error) {
      captured ??= error;
    } finally {
      entry.remove();
      FlutterError.onError = previousOnError;
      ErrorWidget.builder = previousPresenter;
    }

    if (captured == null) return null;
    return _friendlyLayoutRejection(captured!);
  }

  static EditorDropRejected _friendlyLayoutRejection(Object error) {
    final text = error.toString();
    final lower = text.toLowerCase();
    if (lower.contains('infinite') ||
        lower.contains('unbounded') ||
        lower.contains('unconstrained')) {
      return const EditorDropRejected(
        'Este componente não recebe uma altura/largura limitada dentro do '
        'agrupador, então o layout ficaria ilimitado e quebraria o preview.',
        title: 'Componente não cabe neste agrupador',
        suggestion:
            'Tente outro agrupador ou posição, ou reduza o espaçamento/altura '
            'dos componentes vizinhos.',
        kind: EditorDropRejectionKind.layout,
      );
    }
    if (text.contains('RenderFlex') ||
        text.contains('overflowed') ||
        text.contains('Overflow')) {
      return const EditorDropRejected(
        'Este componente não cabe no espaço disponível dentro do agrupador '
        'atual (o conteúdo ultrapassa a largura/altura).',
        title: 'Conteúdo maior que o espaço disponível',
        suggestion:
            'Reduza o tamanho do componente, o espaçamento ou mova-o para '
            'outro agrupador/posição.',
        kind: EditorDropRejectionKind.overflow,
      );
    }
    if (lower.contains('type') &&
        (lower.contains('is not a subtype') || lower.contains('null check'))) {
      return const EditorDropRejected(
        'Uma propriedade do componente está com valor inválido para o tipo '
        'esperado.',
        title: 'Propriedade inválida',
        suggestion:
            'Selecione o componente e revise as propriedades no Inspector '
            '(valores numéricos e opções válidas).',
        kind: EditorDropRejectionKind.layout,
      );
    }
    if (kDebugMode && text.length < 200) {
      return EditorDropRejected(
        'Não foi possível adicionar o componente porque o preview quebraria '
        'com ele: $text',
        title: 'Layout inválido',
        suggestion: 'Tente outro agrupador ou posição.',
        kind: EditorDropRejectionKind.layout,
      );
    }
    return const EditorDropRejected(
      'Não foi possível adicionar o componente porque o preview quebraria '
      'com ele.',
      title: 'Layout inválido',
      suggestion: 'Tente outro agrupador ou posição.',
      kind: EditorDropRejectionKind.layout,
    );
  }
}
