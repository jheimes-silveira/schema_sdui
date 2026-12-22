import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../../components/device_frame.dart';
import '../../theme/app_tokens.dart';
import '../../theme/editorial_papel_theme.dart';
import 'ecommerce_cart.dart';
import 'ecommerce_layout.dart';
import 'event_catalog.dart';
import 'event_log.dart';
import 'event_log_panel.dart';
import 'events_catalog_panel.dart';
import 'overrides_controller.dart';
import 'store_money.dart';

/// Tela de Eventos: catálogo de eventos testáveis · device (loja de
/// demonstração, não editável) · log ao vivo.
///
/// Responsividade (breakpoints do Design System):
/// - >= 1200: três painéis redimensionáveis;
/// - 600–1199: device + menus em abas (Catálogo | Log);
/// - < 600: device em cima e menus em abas embaixo.
class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  final SchemaDataController _overrides = SchemaDataController();
  final EventLogController _log = EventLogController();
  final CartController _cart = CartController();
  final Set<String> _deviceNodeIds = {};
  final Set<String> _deviceNodeTypes = {};

  WidgetNode? _rootNode;
  Object? _layoutError;
  StreamSubscription<SchemaEventRecord>? _engineSub;

  late final List<EventCatalogGroup> _catalog = buildEventCatalog();

  @override
  void initState() {
    super.initState();
    _engineSub = SchemaComponentController.events.listen(_onEngineEvent);
    _cart.addListener(_syncCartToDevice);
    _loadLayout();
  }

  @override
  void dispose() {
    _engineSub?.cancel();
    _cart
      ..removeListener(_syncCartToDevice)
      ..dispose();
    _overrides.dispose();
    _log.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Layout
  // ---------------------------------------------------------------------------

  /// Carrega o layout uma única vez e indexa a árvore do device.
  void _loadLayout() {
    try {
      final root = WidgetNode.fromJson(buildEcommerceLayout());
      _indexDeviceTree(root);
      // Chamado apenas no initState: o primeiro build já usa o nó carregado.
      _rootNode = root;
    } catch (error) {
      _layoutError = error;
    }
  }

  void _indexDeviceTree(WidgetNode root) {
    _deviceNodeIds.clear();
    _deviceNodeTypes.clear();
    void visit(WidgetNode node) {
      _deviceNodeIds.add(node.id);
      _deviceNodeTypes.add(node.type);
      for (final child in node.children) {
        visit(child);
      }
    }

    visit(root);
  }

  // ---------------------------------------------------------------------------
  // Carrinho
  // ---------------------------------------------------------------------------

  /// Espelha o carrinho em dois nós do device com um único rebuild.
  void _syncCartToDevice() {
    _overrides.updateNodes({
      'cart_summary': _cart.toJson(),
      'store_hero': {'cartCount': _cart.count, 'cartTotal': _cart.total},
    });
  }

  void _checkout() {
    if (_cart.isEmpty) {
      _flash('Seu carrinho está vazio.');
      _log.log(EventLogCategory.system, 'Checkout ignorado (carrinho vazio)');
      return;
    }
    final total = formatBrl(_cart.total);
    final count = _cart.count;
    _log.log(
      EventLogCategory.system,
      'Pedido finalizado',
      detail: '$count item(ns) · $total',
    );
    _flash('Pedido de $total finalizado! Obrigado pela compra.');
    _cart.clear();
  }

  void _flash(String message) {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // ---------------------------------------------------------------------------
  // Integração com o motor de eventos
  // ---------------------------------------------------------------------------

  /// Só registra eventos cujo alvo pertence à tela de teste do device.
  bool _belongsToDevice(SchemaEventRecord record) {
    final id = record.targetId;
    if (id != null && id.isNotEmpty) return _deviceNodeIds.contains(id);
    final type = record.targetType;
    if (type != null && type.isNotEmpty) return _deviceNodeTypes.contains(type);
    // Update global (sem alvo) sempre afeta o device.
    return record.category == SchemaEventCategory.update;
  }

  void _onEngineEvent(SchemaEventRecord record) {
    if (!_belongsToDevice(record)) return;
    final target = record.targetId != null
        ? 'id: ${record.targetId}'
        : (record.targetType != null ? 'tipo: ${record.targetType}' : 'global');

    switch (record.category) {
      case SchemaEventCategory.update:
        _log.log(
          EventLogCategory.trigger,
          'Update disparado (${record.data})',
          detail: target,
        );
      case SchemaEventCategory.push:
        _log.log(
          EventLogCategory.push,
          'Push de dados',
          detail: '$target ← ${_summarize(record.data)}',
        );
      case SchemaEventCategory.action:
        _log.log(
          EventLogCategory.action,
          'Ação enviada: ${record.action}',
          detail: '$target · ${_summarize(record.data)}',
        );
      case SchemaEventCategory.actionResponse:
        _log.log(
          record.error != null
              ? EventLogCategory.error
              : EventLogCategory.response,
          record.error != null
              ? 'Falha na ação ${record.action}'
              : 'Resposta da ação ${record.action}',
          detail: record.error != null
              ? '${record.targetType}:${record.targetId} → ${record.error}'
              : '${record.targetType}:${record.targetId} → '
                    '${_summarize(record.data)}',
        );
      case SchemaEventCategory.observation:
        _log.log(
          EventLogCategory.observation,
          'Observação externa',
          detail: '$target ← ${_summarize(record.data)}',
        );
    }
  }

  static String _summarize(Object? value) {
    if (value == null) return 'null';
    final text = value.toString();
    return text.length > 140 ? '${text.substring(0, 140)}…' : text;
  }

  void _runEntry(EventCatalogEntry entry) {
    final runtime = buildEventRuntime(
      overrides: _overrides,
      log: _log,
      cart: _cart,
      messenger: ScaffoldMessenger.maybeOf(context),
    );
    entry.run(runtime);
  }

  void _resetOverrides() {
    _overrides.reset();
    _log.log(EventLogCategory.override, 'Overrides limpos');
    _syncCartToDevice();
  }

  /// Ações emitidas pelos componentes do device (bus do schema).
  void _handleDeviceAction(WidgetNode node, String action, Object? data) {
    _log.log(
      EventLogCategory.action,
      'Evento do device: $action',
      detail: '${node.type}:${node.id} → ${_summarize(data)}',
    );

    final id = data is Map ? data['id']?.toString() : null;
    switch (action) {
      case 'add_to_cart':
        if (_cart.addFromPayload(data)) {
          _flash('Produto adicionado ao carrinho.');
        } else {
          _log.log(
            EventLogCategory.error,
            'Payload inválido em add_to_cart',
            detail: _summarize(data),
          );
        }
      case 'remove_from_cart':
        if (id != null) _cart.remove(id);
      case 'increment_qty':
        if (id != null) _cart.increment(id);
      case 'decrement_qty':
        if (id != null) _cart.decrement(id);
      case 'clear_cart':
        _cart.clear();
      case 'checkout':
        _checkout();
      case 'open_cart':
        _flash('Carrinho: ${_cart.count} item(ns) · ${formatBrl(_cart.total)}');
    }
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (_layoutError != null) {
      return const Center(child: Text('Erro ao carregar a tela de teste.'));
    }
    final rootNode = _rootNode;
    if (rootNode == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final ds = TrTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final Widget content;
        if (width >= AppBreakpoints.desktop) {
          content = _buildWide(rootNode);
        } else if (width >= AppBreakpoints.mobile) {
          content = _buildTwoPane(rootNode);
        } else {
          content = _buildStacked(rootNode);
        }

        // Scaffold interno: o shell (TrScaffold) não registra um Scaffold
        // Material no ScaffoldMessenger, e a tela usa SnackBars.
        return Scaffold(
          backgroundColor: Colors.transparent,
          resizeToAvoidBottomInset: false,
          body: ColoredBox(color: ds.colors.background, child: content),
        );
      },
    );
  }

  /// Desktop: [catálogo] · [device] · [log] redimensionáveis.
  Widget _buildWide(WidgetNode rootNode) {
    final ds = TrTheme.of(context);
    return TrResizable(
      axis: Axis.horizontal,
      minExtents: const [AppSizes.panelMinWidth, 280, AppSizes.panelMinWidth],
      initialRatios: const [0.26, 0.44, 0.30],
      handleSemanticsLabelBuilder: (index) => index == 0
          ? 'Redimensionar catálogo de eventos'
          : 'Redimensionar log de eventos',
      children: [
        _panelSurface(
          child: _capped(
            EventsCatalogPanel(
              groups: _catalog,
              onRun: _runEntry,
              onResetOverrides: _resetOverrides,
            ),
          ),
        ),
        ColoredBox(
          color: ds.colors.surfaceContainerHighest,
          child: _buildDevice(rootNode),
        ),
        _panelSurface(child: _capped(EventLogPanel(controller: _log))),
      ],
    );
  }

  /// Tablet/desktop médio: device + menus em abas.
  Widget _buildTwoPane(WidgetNode rootNode) {
    final ds = TrTheme.of(context);
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: ColoredBox(
            color: ds.colors.surfaceContainerHighest,
            child: _buildDevice(rootNode),
          ),
        ),
        Expanded(flex: 4, child: _buildMenusTabs()),
      ],
    );
  }

  /// Mobile: device em cima; menus em abas embaixo.
  Widget _buildStacked(WidgetNode rootNode) {
    final ds = TrTheme.of(context);
    return Column(
      children: [
        Expanded(
          flex: 5,
          child: ColoredBox(
            color: ds.colors.surfaceContainerHighest,
            child: _buildDevice(rootNode, fillWidth: true),
          ),
        ),
        Expanded(flex: 4, child: _buildMenusTabs()),
      ],
    );
  }

  Widget _panelSurface({required Widget child}) {
    return Material(color: TrTheme.of(context).colors.surface, child: child);
  }

  /// Limita a largura de leitura em painéis muito largos (telas grandes).
  Widget _capped(Widget child) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxPanelWidth),
        child: child,
      ),
    );
  }

  /// Menus do device (catálogo e log) em abas — usado quando não há largura
  /// para os três painéis.
  Widget _buildMenusTabs() {
    final ds = TrTheme.of(context);
    return Material(
      color: ds.colors.surface,
      child: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            ColoredBox(
              color: ds.colors.surface,
              child: TabBar(
                indicatorColor: EditorialPapelTheme.magentaAcessivel,
                indicatorWeight: 3,
                labelColor: ds.colors.onSurface,
                unselectedLabelColor: ds.colors.onSurfaceVariant,
                labelStyle: ds.typography.labelLarge,
                overlayColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return ds.colors.primaryContainer.withValues(alpha: 0.35);
                  }
                  return null;
                }),
                tabs: const [
                  Tab(
                    icon: Icon(Icons.apps_outlined, size: 16),
                    text: 'Catálogo',
                  ),
                  Tab(
                    icon: Icon(Icons.receipt_long_outlined, size: 16),
                    text: 'Log',
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  EventsCatalogPanel(
                    groups: _catalog,
                    onRun: _runEntry,
                    onResetOverrides: _resetOverrides,
                  ),
                  EventLogPanel(controller: _log),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDevice(WidgetNode rootNode, {bool fillWidth = false}) {
    return DeviceFrame(
      fillWidth: fillWidth,
      // A loja do device é um storefront claro (paleta própria); o chrome do
      // app é que segue o tema claro/escuro.
      backgroundColor: const Color(0xFFF7F7FB),
      bottomNavigationBar: _CartBar(cart: _cart, onCheckout: _checkout),
      child: ListenableBuilder(
        listenable: _overrides,
        builder: (context, _) {
          // O nó raiz da loja é uma lista preguiçosa: ela mesma rola.
          return Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
            child: SchemaWidget(
              node: rootNode,
              dataOverrides: _overrides.dataOverrides,
              onAction: _handleDeviceAction,
            ),
          );
        },
      ),
    );
  }
}

/// Barra fixa de carrinho no rodapé do device (padrão de e-commerce).
class _CartBar extends StatelessWidget {
  const _CartBar({required this.cart, required this.onCheckout});

  final CartController cart;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        final empty = cart.isEmpty;
        return Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          decoration: BoxDecoration(
            color: ds.colors.surface,
            border: Border(top: BorderSide(color: ds.colors.outlineVariant)),
          ),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: ds.colors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.shopping_bag_outlined,
                      size: 18,
                      color: ds.colors.onPrimaryContainer,
                    ),
                  ),
                  if (!empty)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        key: const ValueKey('cart-bar-badge'),
                        padding: const EdgeInsets.all(3),
                        constraints: const BoxConstraints(minWidth: 15),
                        decoration: BoxDecoration(
                          color: ds.colors.error,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${cart.count}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: ds.colors.onError,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      empty ? 'Carrinho vazio' : '${cart.count} item(ns)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: ds.colors.onSurfaceVariant,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatBrl(cart.total),
                        key: const ValueKey('cart-bar-total'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: ds.colors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 112),
                child: FilledButton(
                  onPressed: empty ? null : onCheckout,
                  style: FilledButton.styleFrom(
                    backgroundColor: ds.colors.primary,
                    foregroundColor: ds.colors.onPrimary,
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Finalizar'),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
