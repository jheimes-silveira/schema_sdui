import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';

import 'ecommerce_cart.dart';
import 'ecommerce_layout.dart';
import 'event_log.dart';
import 'overrides_controller.dart';
import 'store_money.dart';

/// Contexto de execução de um evento do catálogo: permite que cada entrada
/// altere os overrides do device, dispare eventos do motor, mexa no carrinho e
/// registre no log.
class EventRuntime {
  EventRuntime({
    required this.overrides,
    required this.log,
    required this.cart,
    required this.messenger,
  });

  final SchemaDataController overrides;
  final EventLogController log;
  final CartController cart;
  final ScaffoldMessengerState? messenger;

  void applyOverride(String title, String nodeId, Map<String, dynamic> data) {
    overrides.updateNodeData(nodeId, data);
    log.log(EventLogCategory.override, title, detail: '$nodeId ← $data');
  }

  /// Adiciona um produto do catálogo ao carrinho do device.
  void addProduct(String productId) {
    final product = demoProducts.firstWhere((p) => p.id == productId);
    cart.add(
      id: product.id,
      name: product.name,
      price: product.price,
      image: product.image,
    );
    log.log(
      EventLogCategory.override,
      '${product.name} adicionado ao carrinho',
    );
  }

  void notify(String message) {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Uma entrada do catálogo de eventos testáveis.
///
/// [label] é o nome amigável exibido na tela; [codeName] é o nome real de uso
/// (a chamada de API usada no código). [whatItDoes], [howToUse] e [where] são o
/// conteúdo do diálogo de informação.
class EventCatalogEntry {
  const EventCatalogEntry({
    required this.id,
    required this.label,
    required this.codeName,
    required this.icon,
    required this.description,
    required this.whatItDoes,
    required this.howToUse,
    required this.where,
    required this.run,
  });

  final String id;
  final String label;
  final String codeName;
  final IconData icon;
  final String description;
  final String whatItDoes;
  final String howToUse;
  final List<String> where;
  final void Function(EventRuntime runtime) run;
}

/// Tom semântico de um grupo do catálogo (resolvido pelo painel a partir do
/// tema, para funcionar em claro e escuro).
enum EventCatalogTone { primary, secondary, tertiary, success }

/// Grupo visual do catálogo (ex.: Overrides, Triggers, Ações).
class EventCatalogGroup {
  const EventCatalogGroup({
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.entries,
  });

  final String title;
  final String subtitle;
  final EventCatalogTone tone;
  final List<EventCatalogEntry> entries;
}

const String _catalogFile = 'lib/screens/events/event_catalog.dart';
const String _cartFile = 'lib/screens/events/ecommerce_cart.dart';
const String _pageFile = 'lib/screens/events/events_page.dart';
const String _storeComponents =
    'lib/components/ecommerce_store_components.dart';
const String _engine =
    'schema_sdui: lib/src/schema/schema_component_controller.dart';

/// Catálogo de eventos da demo, espelhando o painel de referência.
///
/// Todos os IDs/ações abaixo existem no layout de `buildEcommerceLayout()`.
List<EventCatalogGroup> buildEventCatalog() {
  return [
    EventCatalogGroup(
      title: 'OVERRIDES (ESTADO GLOBAL)',
      subtitle: 'Sobrescreve dados do device por id de nó.',
      tone: EventCatalogTone.primary,
      entries: [
        EventCatalogEntry(
          id: 'override_discount',
          label: 'Desconto 20%',
          codeName: 'cart.applyDiscount(20)',
          icon: Icons.percent,
          description: 'Aplica 20% de desconto no carrinho.',
          whatItDoes:
              'Recalcula o total do carrinho com 20% de desconto e atualiza '
              'o resumo do carrinho e a barra fixa do device.',
          howToUse:
              'Clique no card para aplicar. No código do host, chame '
              'cart.applyDiscount(20) (ex.: ao validar um cupom).',
          where: [
            _catalogFile,
            '$_cartFile (CartController.applyDiscount)',
            '$_pageFile (_syncCartToDevice)',
          ],
          run: (r) {
            r.cart.applyDiscount(20);
            r.log.log(
              EventLogCategory.override,
              'Desconto de 20% aplicado',
              detail: 'cart_summary ← total ${formatBrl(r.cart.total)}',
            );
          },
        ),
        EventCatalogEntry(
          id: 'override_no_discount',
          label: 'Remover desconto',
          codeName: 'cart.applyDiscount(0)',
          icon: Icons.money_off,
          description: 'Zera o desconto do carrinho.',
          whatItDoes:
              'Zera o percentual de desconto e devolve o total do carrinho ao '
              'valor cheio.',
          howToUse: 'Clique no card para remover o desconto.',
          where: [_catalogFile, '$_cartFile (CartController.applyDiscount)'],
          run: (r) {
            r.cart.applyDiscount(0);
            r.log.log(EventLogCategory.override, 'Desconto removido');
          },
        ),
        EventCatalogEntry(
          id: 'override_hero',
          label: 'Destaque no herói',
          codeName: "overrides.updateNodeData('store_hero', {...})",
          icon: Icons.palette,
          description: 'Muda a cor do título e o acento do herói.',
          whatItDoes:
              'Sobrescreve titleColor e accent do nó store_hero. O herói lê os '
              'overrides via dataOverrides sem alterar o layout JSON.',
          howToUse:
              'Clique para sobrescrever. Use o botão de restaurar no topo do '
              'painel para limpar todos os overrides.',
          where: [
            _catalogFile,
            'lib/screens/events/overrides_controller.dart '
                '(SchemaDataController)',
            '$_storeComponents (StoreHeroComponent)',
          ],
          run: (r) => r.applyOverride('Destaque no herói', 'store_hero', {
            'titleColor': '#FFD54F',
            'accent': '#B23A00',
          }),
        ),
      ],
    ),
    EventCatalogGroup(
      title: 'TRIGGERS (EVENTOS GRANULARES)',
      subtitle: 'Força rebuild de componentes por id, tipo ou global.',
      tone: EventCatalogTone.tertiary,
      entries: [
        EventCatalogEntry(
          id: 'trigger_cart',
          label: 'Update Carrinho (ID)',
          codeName: "SchemaUpdateEvent.byId('cart_summary')",
          icon: Icons.update,
          description: 'Rebuild do resumo do carrinho pelo id.',
          whatItDoes:
              'Dispara um update direcionado ao nó cart_summary. Apenas o '
              'controller desse nó faz setState e reconstrói.',
          howToUse:
              'Clique para disparar. Em código: '
              'SchemaComponentController.dispatchUpdate('
              "SchemaUpdateEvent.byId('cart_summary')).",
          where: [
            _catalogFile,
            'schema_sdui: lib/src/schema/schema_events.dart '
                '(SchemaUpdateEvent)',
            _engine,
          ],
          run: (_) => SchemaComponentController.dispatchUpdate(
            SchemaUpdateEvent.byId('cart_summary'),
          ),
        ),
        EventCatalogEntry(
          id: 'trigger_products',
          label: 'Update Produtos (Type)',
          codeName: "SchemaUpdateEvent.byType('product_card')",
          icon: Icons.auto_awesome_motion,
          description: 'Rebuild de todos os cards de produto pelo tipo.',
          whatItDoes:
              'Dispara um update para todos os nós do tipo product_card de '
              'uma vez (broadcast por tipo).',
          howToUse:
              'Clique para disparar. Em código: '
              "SchemaUpdateEvent.byType('product_card').",
          where: [
            _catalogFile,
            'schema_sdui: lib/src/schema/schema_events.dart '
                '(SchemaUpdateEvent)',
            _engine,
          ],
          run: (_) => SchemaComponentController.dispatchUpdate(
            SchemaUpdateEvent.byType('product_card'),
          ),
        ),
        EventCatalogEntry(
          id: 'trigger_hero',
          label: 'Update Herói (Type)',
          codeName: "SchemaUpdateEvent.byType('store_hero')",
          icon: Icons.image_outlined,
          description: 'Rebuild do herói da loja pelo tipo.',
          whatItDoes: 'Reconstrói o herói da loja (store_hero).',
          howToUse: 'Clique para disparar o update por tipo.',
          where: [
            _catalogFile,
            'schema_sdui: lib/src/schema/schema_events.dart '
                '(SchemaUpdateEvent)',
            _engine,
          ],
          run: (_) => SchemaComponentController.dispatchUpdate(
            SchemaUpdateEvent.byType('store_hero'),
          ),
        ),
        EventCatalogEntry(
          id: 'trigger_global',
          label: 'Global Refresh (stress)',
          codeName: 'SchemaUpdateEvent.all()',
          icon: Icons.public,
          description:
              'Rebuild global — stress test didático (O(N) nós). Evite em produção '
              'com árvores grandes.',
          whatItDoes:
              'Reconstrói todos os componentes montados (custo linear no número '
              'de nós). Use na demo para validar robustez; em apps reais prefira '
              'updates por id ou push direcionado.',
          howToUse:
              'Clique para disparar. Em código: '
              'SchemaComponentController.dispatchUpdate('
              'SchemaUpdateEvent.all()) — apenas em telas pequenas ou manutenção.',
          where: [
            _catalogFile,
            'schema_sdui: lib/src/schema/schema_events.dart '
                '(SchemaUpdateEvent)',
            _engine,
          ],
          run: (_) =>
              SchemaComponentController.dispatchUpdate(SchemaUpdateEvent.all()),
        ),
      ],
    ),
    EventCatalogGroup(
      title: 'COMUNICAÇÃO BIDIRECIONAL (AÇÕES)',
      subtitle: 'Envia ações aos componentes e recebe a resposta.',
      tone: EventCatalogTone.secondary,
      entries: [
        EventCatalogEntry(
          id: 'action_stock',
          label: 'Get Stock (Fone)',
          codeName: "dispatchAction<int>('product_headphones', 'get_stock')",
          icon: Icons.inventory_2_outlined,
          description: 'Pede o estoque atual do fone ao card.',
          whatItDoes:
              'Envia a ação get_stock ao card do fone e aguarda a resposta. '
              'O card devolve o estoque declarado nas propriedades do nó.',
          howToUse:
              'Clique e veja a resposta no snackbar. O retorno vem do '
              'ProductCardComponent.onReceiveAction.',
          where: [
            _catalogFile,
            '$_storeComponents (ProductCardComponent.onReceiveAction)',
            _engine,
          ],
          run: (r) async {
            final stock = await SchemaComponentController.dispatchAction<int>(
              'product_headphones',
              'get_stock',
            );
            r.notify('Estoque do fone: $stock unidades');
          },
        ),
        EventCatalogEntry(
          id: 'action_name',
          label: 'Get Nome (Câmera)',
          codeName: "dispatchAction<String>('product_camera', 'get_name')",
          icon: Icons.card_membership,
          description: 'Pede o nome atual do produto ao card.',
          whatItDoes:
              'Envia get_name ao card da câmera e exibe o nome retornado.',
          howToUse: 'Clique e veja o nome no snackbar.',
          where: [
            _catalogFile,
            '$_storeComponents (ProductCardComponent.onReceiveAction)',
            _engine,
          ],
          run: (r) async {
            final name = await SchemaComponentController.dispatchAction<String>(
              'product_camera',
              'get_name',
            );
            r.notify('Produto: "$name"');
          },
        ),
        EventCatalogEntry(
          id: 'action_checkout',
          label: 'Checkout via Ação',
          codeName: "dispatchAction('cart_summary', 'checkout')",
          icon: Icons.payments_outlined,
          description: 'Envia a ação de checkout ao resumo do carrinho.',
          whatItDoes:
              'Chama onReceiveAction do resumo do carrinho, que emite '
              'checkout no barramento; o host finaliza a compra.',
          howToUse:
              'Adicione um produto antes; clique para finalizar. O host '
              'mostra o total e limpa o carrinho.',
          where: [
            _catalogFile,
            '$_storeComponents (CartSummaryComponent.onReceiveAction)',
            '$_pageFile (_handleDeviceAction / _checkout)',
            _engine,
          ],
          run: (_) => SchemaComponentController.dispatchAction(
            'cart_summary',
            'checkout',
          ),
        ),
        EventCatalogEntry(
          id: 'action_clear',
          label: 'Limpar via Ação',
          codeName: "dispatchAction('cart_summary', 'clear_cart')",
          icon: Icons.clear_all,
          description: 'Envia a ação de limpar ao resumo do carrinho.',
          whatItDoes:
              'O resumo emite clear_cart no barramento; o host esvazia o '
              'carrinho.',
          howToUse: 'Clique para esvaziar o carrinho pelo canal de ações.',
          where: [
            _catalogFile,
            '$_storeComponents (CartSummaryComponent.onReceiveAction)',
            '$_pageFile (_handleDeviceAction)',
            _engine,
          ],
          run: (_) => SchemaComponentController.dispatchAction(
            'cart_summary',
            'clear_cart',
          ),
        ),
      ],
    ),
    EventCatalogGroup(
      title: 'CARRINHO (ESTADO LOCAL)',
      subtitle: 'Manipula o carrinho diretamente pelo host.',
      tone: EventCatalogTone.success,
      entries: [
        EventCatalogEntry(
          id: 'cart_add_headphones',
          label: 'Adicionar fone',
          codeName: "cart.add(id: 'headphones', ...)",
          icon: Icons.add_shopping_cart,
          description: 'Adiciona o fone ao carrinho.',
          whatItDoes:
              'Adiciona o fone ao carrinho do host e sincroniza o estado '
              'para o device.',
          howToUse:
              'Clique para adicionar. Equivale a tocar no + do card do fone.',
          where: [
            _catalogFile,
            '$_cartFile (CartController.add)',
            'lib/screens/events/ecommerce_layout.dart (demoProducts)',
          ],
          run: (r) => r.addProduct('headphones'),
        ),
        EventCatalogEntry(
          id: 'cart_add_camera',
          label: 'Adicionar câmera',
          codeName: "cart.add(id: 'camera', ...)",
          icon: Icons.add_shopping_cart,
          description: 'Adiciona a câmera ao carrinho.',
          whatItDoes:
              'Adiciona a câmera ao carrinho do host e sincroniza o estado '
              'para o device.',
          howToUse:
              'Clique para adicionar. Equivale a tocar no + do card da câmera.',
          where: [
            _catalogFile,
            '$_cartFile (CartController.add)',
            'lib/screens/events/ecommerce_layout.dart (demoProducts)',
          ],
          run: (r) => r.addProduct('camera'),
        ),
        EventCatalogEntry(
          id: 'cart_clear',
          label: 'Esvaziar carrinho',
          codeName: 'cart.clear()',
          icon: Icons.remove_shopping_cart,
          description: 'Remove todos os itens do carrinho.',
          whatItDoes:
              'Remove todos os itens, zera o desconto e atualiza o device.',
          howToUse: 'Clique para esvaziar. O botão também existe no resumo.',
          where: [_catalogFile, '$_cartFile (CartController.clear)'],
          run: (r) {
            r.cart.clear();
            r.log.log(EventLogCategory.override, 'Carrinho esvaziado');
          },
        ),
      ],
    ),
  ];
}
