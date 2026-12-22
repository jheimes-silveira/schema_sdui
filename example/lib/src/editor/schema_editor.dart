import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:trama_ui/trama_ui.dart';

import '../../widgets/menu_lateral_one_header.dart';
import '../../drag_and_drop/canvas_delete_fab.dart';
import '../../drag_and_drop/editor_drag_scope.dart';
import '../../theme/app_tokens.dart';
import 'canvas/canvas_drop_zone.dart';
import 'canvas/phone_preview.dart';
import 'palette_help.dart';
import 'schema_editor_state.dart';
import 'sidebar/component_palette_rail.dart';
import 'sidebar/inspector_rail.dart';
import 'sidebar/widget_palette.dart';

/// Editor da demo: menu lateral 1 (paleta) · device central · menu lateral 2 (inspector + JSON).
///
/// - Painéis laterais recolhíveis (expandido / apenas ícones).
/// - Sem AppBar acima do device: o canvas ocupa toda a área útil.
/// - Botão de exclusão fica à direita do device, centralizado verticalmente.
class SchemaEditor extends StatefulWidget {
  const SchemaEditor({super.key, this.initialState, this.onSchemaChanged});

  final SchemaEditorState? initialState;
  final ValueChanged<Map<String, dynamic>>? onSchemaChanged;

  @override
  State<SchemaEditor> createState() => _SchemaEditorState();
}

class _SchemaEditorState extends State<SchemaEditor> {
  late final SchemaEditorState _editorState;
  final FocusNode _focusNode = FocusNode();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final EditorDragSession _dragSession;

  bool? _paletteCollapsedByUser;
  bool? _inspectorCollapsedByUser;
  Timer? _saveDebounce;

  /// Abaixo do desktop do DS os rails começam recolhidos (mais canvas).
  bool get _autoCollapseRails =>
      MediaQuery.sizeOf(context).width < AppBreakpoints.desktop;

  bool get _paletteCollapsed => _paletteCollapsedByUser ?? _autoCollapseRails;

  bool get _inspectorCollapsed =>
      _inspectorCollapsedByUser ?? _autoCollapseRails;

  @override
  void initState() {
    super.initState();
    _editorState = widget.initialState ?? SchemaEditorState();
    _dragSession = EditorDragSession();
    _editorState.structureChanged.addListener(_onStateChanged);
    _editorState.propertiesChanged.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _saveDebounce?.cancel();
    _dragSession.dispose();
    _editorState.structureChanged.removeListener(_onStateChanged);
    _editorState.propertiesChanged.removeListener(_onStateChanged);
    if (widget.initialState == null) {
      _editorState.dispose();
    }
    _focusNode.dispose();
    super.dispose();
  }

  /// Serializa o schema no máximo a cada 400 ms (agrupa teclas/arrastes).
  void _onStateChanged() {
    if (widget.onSchemaChanged == null) return;
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 400), () {
      widget.onSchemaChanged?.call(_editorState.toSchema());
    });
  }

  void _togglePalette() {
    setState(() => _paletteCollapsedByUser = !_paletteCollapsed);
  }

  void _toggleInspector() {
    setState(() => _inspectorCollapsedByUser = !_inspectorCollapsed);
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: (event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape) {
          _editorState.clearSelection();
        }
      },
      child: EditorDragScope(
        session: _dragSession,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Desktop/tablet a partir do breakpoint mobile do DS: rails fixos
            // (colapsados por padrão até 1200). Abaixo disso, overlays.
            if (constraints.maxWidth >= AppBreakpoints.mobile) {
              return _buildDesktopLayout();
            }
            return _buildMobileLayout();
          },
        ),
      ),
    );
  }

  /// Área do device + botão de exclusão posicionado à sua direita.
  Widget _buildDeviceArea() {
    return Row(
      children: [
        Expanded(
          child: Center(
            child: RepaintBoundary(child: CanvasDropZone(state: _editorState)),
          ),
        ),
        SizedBox(
          width: PhonePreview.rightGutter,
          child: Center(child: AnimatedEditorDeleteButton(state: _editorState)),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    final ds = TrTheme.of(context);
    return Scaffold(
      backgroundColor: ds.colors.background,
      body: Row(
        children: [
          ComponentPaletteRail(
            state: _editorState,
            collapsed: _paletteCollapsed,
            onToggle: _togglePalette,
          ),
          Expanded(
            child: Container(
              color: ds.colors.surfaceContainerHighest,
              child: _buildDeviceArea(),
            ),
          ),
          InspectorRail(
            state: _editorState,
            collapsed: _inspectorCollapsed,
            onToggle: _toggleInspector,
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    final ds = TrTheme.of(context);
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: ds.colors.background,
      drawer: Drawer(
        width: ComponentPaletteRail.width,
        child: SafeArea(
          child: Column(
            children: [
              PaletteDrawerHeader(onInfo: () => showPaletteHelpDialog(context)),
              Expanded(
                child: SingleChildScrollView(
                  child: WidgetPalette(state: _editorState),
                ),
              ),
              const MenuLateralOneFooter(),
            ],
          ),
        ),
      ),
      endDrawer: Drawer(
        width: InspectorRail.width,
        child: SafeArea(child: InspectorRail(state: _editorState)),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              // Espaço para os botões flutuantes não cobrirem o device.
              child: Padding(
                padding: const EdgeInsets.only(top: 56),
                child: _buildDeviceArea(),
              ),
            ),
            // Sem AppBar: controles compactos sobrepostos para abrir os menus.
            Positioned(
              top: 4,
              left: 4,
              child: _OverlayToolbarButton(
                icon: Icons.widgets_outlined,
                tooltip: 'Menu 1 — Componentes',
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: _OverlayToolbarButton(
                icon: Icons.tune,
                tooltip: 'Menu 2 — Inspector',
                onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverlayToolbarButton extends StatelessWidget {
  const _OverlayToolbarButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      elevation: 2,
      shape: const CircleBorder(),
      child: IconButton(
        icon: Icon(icon, size: 20),
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }
}
