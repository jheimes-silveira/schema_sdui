import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../screens/events/store_money.dart';
import '../theme/editorial_store_palette.dart';
import '../widgets/editorial/editorial_media_frame.dart';

/// Componentes de negócio da loja de demonstração da tela de Eventos.
///
/// A loja no device usa [EditorialStorePalette] — mesma identidade editorial
/// (papel, tinta, marca-texto, magenta pontual) com leitura de e-commerce.

/// Área mínima de toque (WCAG 2.5.8 + Material).
const double _touchTarget = 44;

Color _hexColor(Object? value, Color fallback) {
  if (value is! String || value.isEmpty) return fallback;
  final cleaned = value.replaceAll('#', '');
  final parsed = int.tryParse(
    cleaned.length == 6 ? 'FF$cleaned' : cleaned,
    radix: 16,
  );
  return parsed == null ? fallback : Color(parsed);
}

Map<String, dynamic> _props(WidgetNode node, Object? data) {
  final merged = <String, dynamic>{...node.properties};
  if (data is Map<String, dynamic>) merged.addAll(data);
  return merged;
}

/// Formata em pt-BR: `R$ 1.234,56`.
String _money(num value) => formatBrl(value);

Widget _stars(BuildContext context, double rating) {
  final store = context.storePalette;
  final filled = rating.round().clamp(0, 5);
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < 5; i++)
        Icon(
          i < filled ? Icons.star_rounded : Icons.star_border_rounded,
          size: 11,
          color: store.star,
        ),
      const SizedBox(width: 3),
      Text(
        rating.toStringAsFixed(1),
        style: store.ds.typography.labelSmall.copyWith(color: store.muted),
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Herói da loja
// ---------------------------------------------------------------------------

class StoreHeroComponent extends ComponentDefinition {
  @override
  String get type => 'store_hero';

  @override
  String get name => 'Herói da Loja';

  @override
  String get description => 'Banner da loja com contador do carrinho.';

  @override
  bool get acceptsChildren => false;

  @override
  Map<String, dynamic> get properties => {
    'storeName': 'Minha Loja',
    'tagline': 'Os melhores produtos com entrega rápida',
    'heroImage': 'assets/banners/hero.png',
  };

  @override
  ComponentBuilder get builder => (context, node, children, {data}) {
    final store = context.storePalette;
    final p = _props(node, data);
    final cartCount = (p['cartCount'] as num?)?.toInt() ?? 0;
    final titleColor = _hexColor(p['titleColor'], store.paper);
    final accent = _hexColor(p['accent'], store.highlight);
    final bus = SchemaActionScope.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    final compactHero = scale > 1.35;
    final heroHeight = (188.0 * scale).clamp(188.0, 300.0);
    final cacheWidth =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .round()
            .clamp(320, 1200);

    return EditorialMediaFrame(
      height: heroHeight,
      borderRadius: store.radiusLg,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            p['heroImage']?.toString() ?? '',
            fit: BoxFit.cover,
            width: double.infinity,
            height: heroHeight,
            cacheWidth: cacheWidth,
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              if (wasSynchronouslyLoaded || frame != null) return child;
              return TrSkeleton(child: ColoredBox(color: store.line));
            },
            errorBuilder: (_, _, _) => DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [store.ink, store.paper],
                ),
              ),
            ),
          ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                  colors: [store.heroScrim, store.heroScrimLight],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: p['badge'] == null
                              ? const SizedBox.shrink()
                              : Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent,
                                    borderRadius: store.radiusSm,
                                    border: Border.all(
                                      color: store.ink,
                                      width: store.borderWidth,
                                    ),
                                  ),
                                  child: Text(
                                    p['badge'].toString(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: store.ds.typography.labelSmall
                                        .copyWith(
                                          letterSpacing: 0.6,
                                          color: store.onHighlight,
                                        ),
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Semantics(
                        button: true,
                        label: 'Carrinho, $cartCount itens',
                        child: Material(
                          color: store.highlight,
                          shape: RoundedRectangleBorder(
                            borderRadius: store.radiusSm,
                            side: BorderSide(
                              color: store.ink,
                              width: store.borderWidth,
                            ),
                          ),
                          child: InkWell(
                            borderRadius: store.radiusSm,
                            focusColor: store.highlight.withValues(alpha: 0.7),
                            onTap: () => bus.emit(node, 'open_cart', {
                              'count': cartCount,
                            }),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: 44,
                                minWidth: _touchTarget,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ExcludeSemantics(
                                      child: Icon(
                                        Icons.shopping_bag_outlined,
                                        size: 16,
                                        color: store.onHighlight,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    ExcludeSemantics(
                                      child: Text(
                                        '$cartCount',
                                        key: const ValueKey('cart-badge'),
                                        style: store.ds.typography.labelMedium
                                            .copyWith(color: store.onHighlight),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    p['storeName']?.toString() ?? 'Minha Loja',
                    maxLines: compactHero ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: store.storeName.copyWith(
                      color: titleColor,
                      height: 1.1,
                    ),
                  ),
                  if (p['tagline'] != null)
                    Text(
                      p['tagline'].toString(),
                      maxLines: compactHero ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: store.ds.typography.bodySmall.copyWith(
                        color: titleColor.withValues(alpha: 0.92),
                      ),
                    ),
                  if (!compactHero) ...[
                    SizedBox(height: store.ds.spacing.xs),
                    Wrap(
                      spacing: store.ds.spacing.sm,
                      runSpacing: store.ds.spacing.xxs,
                      children: [
                        _heroPerk(
                          context,
                          Icons.local_shipping_outlined,
                          'Frete grátis',
                        ),
                        _heroPerk(context, Icons.credit_card, 'Até 12x'),
                        _heroPerk(
                          context,
                          Icons.verified_outlined,
                          'Compra segura',
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  };
}

Widget _heroPerk(BuildContext context, IconData icon, String label) {
  final store = context.storePalette;
  final color = store.paper.withValues(alpha: 0.9);
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 12, color: color),
      const SizedBox(width: 3),
      Text(label, style: store.ds.typography.labelSmall.copyWith(color: color)),
    ],
  );
}

// ---------------------------------------------------------------------------
// Título de seção
// ---------------------------------------------------------------------------

class SectionTitleComponent extends ComponentDefinition {
  @override
  String get type => 'section_title';

  @override
  String get name => 'Título de Seção';

  @override
  String get description => 'Cabeçalho de seção com subtítulo e selo opcional.';

  @override
  bool get acceptsChildren => false;

  @override
  Map<String, dynamic> get properties => {'title': 'Seção', 'subtitle': ''};

  @override
  ComponentBuilder get builder => (context, node, children, {data}) {
    final store = context.storePalette;
    final p = _props(node, data);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    p['title']?.toString() ?? 'Seção',
                    style: store.sectionTitle.copyWith(color: store.ink),
                  ),
                ),
                if ((p['subtitle']?.toString() ?? '').isNotEmpty)
                  Text(
                    p['subtitle'].toString(),
                    style: store.ds.typography.bodySmall.copyWith(
                      color: store.muted,
                    ),
                  ),
              ],
            ),
          ),
          if (p['badge'] != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: store.highlight,
                borderRadius: store.radiusSm,
                border: Border.all(color: store.ink, width: store.borderWidth),
              ),
              child: Text(
                p['badge'].toString(),
                style: store.ds.typography.labelSmall.copyWith(
                  color: store.onHighlight,
                ),
              ),
            ),
        ],
      ),
    );
  };
}

// ---------------------------------------------------------------------------
// Card de produto
// ---------------------------------------------------------------------------

class ProductCardComponent extends ComponentDefinition {
  @override
  String get type => 'product_card';

  @override
  String get name => 'Card de Produto (Loja)';

  @override
  String get description => 'Produto com imagem, preço e botão de adicionar.';

  @override
  bool get acceptsChildren => false;

  @override
  Map<String, dynamic> get properties => {
    'productId': 'produto',
    'name': 'Produto',
    'category': 'Geral',
    'price': 99.9,
    'image': '',
    'rating': 4.5,
    'stock': 10,
  };

  @override
  FutureOr<Object?> onReceiveAction(
    BuildContext context,
    WidgetNode node,
    String action,
    Object? data,
  ) {
    final p = _props(node, data);
    switch (action) {
      case 'get_stock':
        return (p['stock'] as num?)?.toInt() ?? 0;
      case 'get_name':
        return p['name']?.toString() ?? '';
      case 'add_to_cart':
        SchemaActionScope.of(context).emit(node, 'add_to_cart', {
          'id': p['productId']?.toString() ?? node.id,
          'name': p['name']?.toString() ?? 'Produto',
          'price': (p['price'] as num?)?.toDouble() ?? 0,
          'image': p['image']?.toString() ?? '',
        });
        return 'ok';
    }
    return null;
  }

  @override
  ComponentBuilder get builder => (context, node, children, {data}) {
    final store = context.storePalette;
    final p = _props(node, data);
    final productId = p['productId']?.toString() ?? node.id;
    final productName = p['name']?.toString() ?? 'Produto';
    final price = (p['price'] as num?)?.toDouble() ?? 0;
    final oldPrice = (p['oldPrice'] as num?)?.toDouble();
    final rating = (p['rating'] as num?)?.toDouble() ?? 0;
    final badge = p['badge']?.toString();
    final bus = SchemaActionScope.of(context);

    return Container(
      padding: EdgeInsets.all(store.ds.spacing.sm),
      decoration: BoxDecoration(
        color: store.surface,
        borderRadius: store.radiusMd,
        border: Border.all(color: store.line, width: store.borderWidth),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              EditorialMediaFrame.asset(
                context,
                path: p['image']?.toString() ?? '',
                size: 64,
                mediaSize: EditorialMediaSize.product,
              ),
              if (badge != null)
                Positioned(
                  top: -4,
                  left: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: badge.contains('%')
                          ? store.highlight
                          : store.promo,
                      borderRadius: store.radiusSm,
                      border: Border.all(
                        color: store.ink,
                        width: store.borderWidth,
                      ),
                    ),
                    child: Text(
                      badge,
                      style: store.ds.typography.labelSmall.copyWith(
                        color: badge.contains('%')
                            ? store.onHighlight
                            : store.onPrimary,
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
              children: [
                Text(
                  (p['category']?.toString() ?? 'Geral').toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: store.eyebrow.copyWith(color: store.muted),
                ),
                Text(
                  productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: store.ds.typography.titleSmall.copyWith(
                    height: 1.12,
                    color: store.ink,
                  ),
                ),
                const SizedBox(height: 2),
                _stars(context, rating),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _money(price),
                              style: store.ds.typography.titleMedium.copyWith(
                                fontWeight: FontWeight.w900,
                                color: store.ink,
                              ),
                            ),
                          ),
                          if (oldPrice != null)
                            Text(
                              _money(oldPrice),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: store.ds.typography.labelSmall.copyWith(
                                color: store.muted,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                        ],
                      ),
                    ),
                    _AddButton(
                      key: ValueKey('add-$productId'),
                      label: 'Adicionar $productName ao carrinho',
                      onPressed: () {
                        bus.emit(node, 'add_to_cart', {
                          'id': productId,
                          'name': productName,
                          'price': price,
                          'image': p['image']?.toString() ?? '',
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  };
}

/// Botão de adicionar: área de toque de 44×44 com visual circular de 32.
class _AddButton extends StatelessWidget {
  const _AddButton({super.key, required this.onPressed, required this.label});

  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    final store = context.storePalette;
    return SizedBox(
      width: _touchTarget,
      height: _touchTarget,
      child: Material(
        color: Colors.transparent,
        child: Semantics(
          button: true,
          label: label,
          child: InkWell(
            customBorder: const CircleBorder(),
            focusColor: store.highlight.withValues(alpha: 0.45),
            onTap: onPressed,
            child: Center(
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: store.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: store.ink,
                    width: store.borderWidth,
                  ),
                ),
                child: Icon(
                  Icons.add_shopping_cart,
                  size: 17,
                  color: store.onPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Carrinho
// ---------------------------------------------------------------------------

class CartSummaryComponent extends ComponentDefinition {
  @override
  String get type => 'cart_summary';

  @override
  String get name => 'Resumo do Carrinho';

  @override
  String get description =>
      'Itens do carrinho com quantidade, total e checkout.';

  @override
  bool get acceptsChildren => false;

  @override
  Map<String, dynamic> get properties => {'shipping': 0.0};

  @override
  FutureOr<Object?> onReceiveAction(
    BuildContext context,
    WidgetNode node,
    String action,
    Object? data,
  ) {
    final bus = SchemaActionScope.of(context);
    switch (action) {
      case 'checkout':
        bus.emit(node, 'checkout', data);
        return 'checkout solicitado';
      case 'clear_cart':
        bus.emit(node, 'clear_cart', data);
        return 'carrinho limpo';
      case 'get_shipping':
        return (node.properties['shipping'] as num?)?.toDouble() ?? 0.0;
    }
    return null;
  }

  @override
  ComponentBuilder get builder => (context, node, children, {data}) {
    final store = context.storePalette;
    final p = _props(node, data);
    final items = p['items'] is List ? p['items'] as List : const [];
    final count = (p['count'] as num?)?.toInt() ?? 0;
    final subtotal = (p['subtotal'] as num?)?.toDouble() ?? 0;
    final discount = (p['discount'] as num?)?.toDouble() ?? 0;
    final discountPercent = (p['discountPercent'] as num?)?.toDouble() ?? 0;
    final total = (p['total'] as num?)?.toDouble() ?? 0;
    final shipping = (p['shipping'] as num?)?.toDouble() ?? 0;
    final bus = SchemaActionScope.of(context);

    return Container(
      decoration: BoxDecoration(
        color: store.surface,
        borderRadius: store.radiusLg,
        border: Border.all(color: store.line, width: store.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Icon(Icons.shopping_cart_outlined, size: 17, color: store.ink),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Carrinho',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: store.ds.typography.titleSmall.copyWith(
                      color: store.ink,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: store.highlight,
                    borderRadius: store.radiusSm,
                    border: Border.all(
                      color: store.ink,
                      width: store.borderWidth,
                    ),
                  ),
                  child: Text(
                    '$count item(ns)',
                    key: const ValueKey('cart-count'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: store.ds.typography.labelSmall.copyWith(
                      color: store.onHighlight,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: store.line),
          if (items.isEmpty)
            Padding(
              key: const ValueKey('cart-empty'),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 26),
              child: Column(
                children: [
                  Icon(
                    Icons.remove_shopping_cart_outlined,
                    size: 32,
                    color: store.muted.withValues(alpha: 0.7),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Seu carrinho está vazio',
                    style: store.ds.typography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: store.ink,
                    ),
                  ),
                  Text(
                    'Toque no + de um produto acima.',
                    style: store.ds.typography.bodySmall.copyWith(
                      color: store.muted,
                    ),
                  ),
                ],
              ),
            )
          else ...[
            for (final raw in items)
              if (raw is Map<String, dynamic>)
                _CartRow(item: raw, node: node, bus: bus),
            Divider(height: 1, color: store.line),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
              child: Column(
                children: [
                  _totalRow(context, 'Subtotal', _money(subtotal)),
                  if (discount > 0)
                    _totalRow(
                      context,
                      'Desconto (${discountPercent.toStringAsFixed(0)}%)',
                      '- ${_money(discount)}',
                      color: store.success,
                    ),
                  _totalRow(
                    context,
                    'Frete',
                    shipping == 0 ? 'Grátis' : _money(shipping),
                    color: shipping == 0 ? store.success : store.muted,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        'Total',
                        style: store.ds.typography.titleSmall.copyWith(
                          color: store.ink,
                        ),
                      ),
                      const Spacer(),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            _money(total),
                            key: const ValueKey('cart-total'),
                            style: store.ds.typography.titleMedium.copyWith(
                              fontWeight: FontWeight.w900,
                              color: store.ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const ValueKey('checkout-button'),
                    onPressed: items.isEmpty
                        ? null
                        : () => bus.emit(node, 'checkout', {
                            'total': total,
                            'count': count,
                          }),
                    style: FilledButton.styleFrom(
                      backgroundColor: store.primary,
                      foregroundColor: store.onPrimary,
                      minimumSize: const Size(double.infinity, _touchTarget),
                      shape: RoundedRectangleBorder(
                        borderRadius: store.radiusMd,
                        side: BorderSide(
                          color: store.ink,
                          width: store.borderWidth,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.lock_outline, size: 16),
                    label: Text(
                      'Finalizar compra',
                      style: store.ds.typography.labelLarge,
                    ),
                  ),
                ),
                if (items.isNotEmpty)
                  TextButton(
                    key: const ValueKey('clear-cart-button'),
                    onPressed: () => bus.emit(node, 'clear_cart', {}),
                    child: Text(
                      'Limpar carrinho',
                      style: store.ds.typography.bodySmall.copyWith(
                        color: store.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  };
}

Widget _totalRow(
  BuildContext context,
  String label,
  String value, {
  Color? color,
}) {
  final store = context.storePalette;
  final resolved = color ?? store.muted;
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 1.5),
    child: Row(
      children: [
        Text(
          label,
          style: store.ds.typography.bodySmall.copyWith(color: resolved),
        ),
        const Spacer(),
        Text(
          value,
          style: store.ds.typography.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
            color: resolved,
          ),
        ),
      ],
    ),
  );
}

class _CartRow extends StatelessWidget {
  const _CartRow({required this.item, required this.node, required this.bus});

  final Map<String, dynamic> item;
  final WidgetNode node;
  final SchemaActionBus bus;

  @override
  Widget build(BuildContext context) {
    final store = context.storePalette;
    final id = item['id']?.toString() ?? '';
    final quantity = (item['quantity'] as num?)?.toInt() ?? 1;
    final subtotal = (item['subtotal'] as num?)?.toDouble() ?? 0;
    final price = (item['price'] as num?)?.toDouble() ?? 0;

    return Padding(
      key: ValueKey('cart-item-$id'),
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EditorialMediaFrame.asset(
            context,
            path: item['image']?.toString() ?? '',
            size: 36,
            mediaSize: EditorialMediaSize.thumbnail,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item['name']?.toString() ?? 'Produto',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: store.ds.typography.bodyMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: store.ink,
                        ),
                      ),
                    ),
                    _QtyButton(
                      key: ValueKey('remove-$id'),
                      icon: Icons.delete_outline,
                      tooltip: 'Remover do carrinho',
                      color: store.danger,
                      onTap: () =>
                          bus.emit(node, 'remove_from_cart', {'id': id}),
                    ),
                  ],
                ),
                Text(
                  '${_money(price)} / un.',
                  style: store.ds.typography.labelSmall.copyWith(
                    color: store.muted,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _QtyStepper(
                      id: id,
                      quantity: quantity,
                      onDecrement: () =>
                          bus.emit(node, 'decrement_qty', {'id': id}),
                      onIncrement: () =>
                          bus.emit(node, 'increment_qty', {'id': id}),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            _money(subtotal),
                            style: store.ds.typography.bodyMedium.copyWith(
                              fontWeight: FontWeight.w800,
                              color: store.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyStepper extends StatelessWidget {
  const _QtyStepper({
    required this.id,
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  final String id;
  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final store = context.storePalette;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: store.line, width: store.borderWidth),
        borderRadius: store.radiusSm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QtyButton(
            key: ValueKey('dec-$id'),
            icon: Icons.remove,
            tooltip: 'Diminuir quantidade',
            onTap: onDecrement,
          ),
          Text(
            '$quantity',
            style: store.ds.typography.labelMedium.copyWith(color: store.ink),
          ),
          _QtyButton(
            key: ValueKey('inc-$id'),
            icon: Icons.add,
            tooltip: 'Aumentar quantidade',
            onTap: onIncrement,
          ),
        ],
      ),
    );
  }
}

/// Botão de quantidade/remoção com área de toque de 36 e tooltip acessível.
class _QtyButton extends StatelessWidget {
  const _QtyButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.color,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final store = context.storePalette;
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      iconSize: 16,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      icon: Icon(icon, color: color ?? store.ink),
    );
  }
}
