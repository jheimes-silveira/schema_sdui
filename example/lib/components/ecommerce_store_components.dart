import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../screens/events/store_money.dart';

/// Componentes de negócio da loja de demonstração da tela de Eventos.
///
/// A loja dentro do device é intencionalmente um "storefront" claro, com
/// paleta própria de e-commerce (contraste validado sobre branco). O chrome
/// do app (painéis, rails, shell) é que segue o tema claro/escuro do Design
/// System.

// Paleta da loja (contraste AA sobre branco nos textos).
const Color _ink = Color(0xFF1B1B2F);
const Color _muted = Color(0xFF5B6270);
const Color _brand = Color(0xFF4C46BE);
const Color _accent = Color(0xFFB23A00);
const Color _line = Color(0xFFE8E8F2);
const Color _success = Color(0xFF1B5E20);
const Color _danger = Color(0xFFB3261E);
const Color _star = Color(0xFFB45309);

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

Widget _productImage(
  BuildContext context,
  String? path, {
  double size = 78,
  double radius = 14,
}) {
  final cacheWidth = (size * MediaQuery.devicePixelRatioOf(context)).round();
  return ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: Image.asset(
      path ?? '',
      width: size,
      height: size,
      fit: BoxFit.cover,
      cacheWidth: cacheWidth,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) return child;
        // Estado de carregamento do asset com o skeleton do Design System.
        return TrSkeleton(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
        );
      },
      errorBuilder: (_, _, _) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: _brand.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(radius),
        ),
        child: const Icon(Icons.shopping_bag_outlined, color: _brand),
      ),
    ),
  );
}

Widget _stars(double rating) {
  final filled = rating.round().clamp(0, 5);
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < 5; i++)
        Icon(
          i < filled ? Icons.star_rounded : Icons.star_border_rounded,
          size: 11,
          color: _star,
        ),
      const SizedBox(width: 3),
      Text(
        rating.toStringAsFixed(1),
        style: const TextStyle(fontSize: 11, color: _muted),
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
    final p = _props(node, data);
    final cartCount = (p['cartCount'] as num?)?.toInt() ?? 0;
    final titleColor = _hexColor(p['titleColor'], Colors.white);
    final accent = _hexColor(p['accent'], _accent);
    final bus = SchemaActionScope.of(context);
    // Cresce um pouco com texto ampliado, sem estourar o layout.
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.35);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 162 * scale,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              p['heroImage']?.toString() ?? '',
              fit: BoxFit.cover,
              frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                if (wasSynchronouslyLoaded || frame != null) return child;
                return TrSkeleton(
                  child: Container(color: Colors.grey.shade300),
                );
              },
              errorBuilder: (_, _, _) => const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF4C46BE), Color(0xFF9B46C8)],
                  ),
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0x88000000), Color(0x11000000)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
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
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    p['badge'].toString(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.6,
                                      color: Colors.white,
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
                          color: Colors.white.withValues(alpha: 0.24),
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            focusColor: Colors.white.withValues(alpha: 0.25),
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
                                    const ExcludeSemantics(
                                      child: Icon(
                                        Icons.shopping_bag_outlined,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    ExcludeSemantics(
                                      child: Text(
                                        '$cartCount',
                                        key: const ValueKey('cart-badge'),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.4,
                      color: titleColor,
                    ),
                  ),
                  if (p['tagline'] != null)
                    Text(
                      p['tagline'].toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: titleColor.withValues(alpha: 0.9),
                      ),
                    ),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        _heroPerk(
                          Icons.local_shipping_outlined,
                          'Frete grátis',
                        ),
                        const SizedBox(width: 12),
                        _heroPerk(Icons.credit_card, 'Até 12x'),
                        const SizedBox(width: 12),
                        _heroPerk(Icons.verified_outlined, 'Compra segura'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  };
}

Widget _heroPerk(IconData icon, String label) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 12, color: Colors.white70),
      const SizedBox(width: 3),
      Text(label, style: const TextStyle(fontSize: 11, color: Colors.white70)),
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
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                ),
                if ((p['subtitle']?.toString() ?? '').isNotEmpty)
                  Text(
                    p['subtitle'].toString(),
                    style: const TextStyle(fontSize: 12, color: _muted),
                  ),
              ],
            ),
          ),
          if (p['badge'] != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _brand.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                p['badge'].toString(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _brand,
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
    final p = _props(node, data);
    final productId = p['productId']?.toString() ?? node.id;
    final productName = p['name']?.toString() ?? 'Produto';
    final price = (p['price'] as num?)?.toDouble() ?? 0;
    final oldPrice = (p['oldPrice'] as num?)?.toDouble();
    final rating = (p['rating'] as num?)?.toDouble() ?? 0;
    final badge = p['badge']?.toString();
    final bus = SchemaActionScope.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _line),
        boxShadow: [
          BoxShadow(
            color: _ink.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              _productImage(
                context,
                p['image']?.toString(),
                size: 64,
                radius: 12,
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
                      color: _accent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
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
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: _brand,
                  ),
                ),
                Text(
                  productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    height: 1.12,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 2),
                _stars(rating),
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
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: _ink,
                              ),
                            ),
                          ),
                          if (oldPrice != null)
                            Text(
                              _money(oldPrice),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: _muted,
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
            focusColor: _brand.withValues(alpha: 0.2),
            onTap: onPressed,
            child: Center(
              child: Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: _brand,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add_shopping_cart,
                  size: 17,
                  color: Colors.white,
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                const Icon(Icons.shopping_cart_outlined, size: 17, color: _ink),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Carrinho',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _brand.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$count item(ns)',
                    key: const ValueKey('cart-count'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _brand,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: _line),
          if (items.isEmpty)
            Padding(
              key: const ValueKey('cart-empty'),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 26),
              child: Column(
                children: [
                  Icon(
                    Icons.remove_shopping_cart_outlined,
                    size: 32,
                    color: _muted.withValues(alpha: 0.7),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Seu carrinho está vazio',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: _ink,
                    ),
                  ),
                  const Text(
                    'Toque no + de um produto acima.',
                    style: TextStyle(fontSize: 11.5, color: _muted),
                  ),
                ],
              ),
            )
          else ...[
            for (final raw in items)
              if (raw is Map<String, dynamic>)
                _CartRow(item: raw, node: node, bus: bus),
            const Divider(height: 1, color: _line),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
              child: Column(
                children: [
                  _totalRow('Subtotal', _money(subtotal)),
                  if (discount > 0)
                    _totalRow(
                      'Desconto (${discountPercent.toStringAsFixed(0)}%)',
                      '- ${_money(discount)}',
                      color: _success,
                    ),
                  _totalRow(
                    'Frete',
                    shipping == 0 ? 'Grátis' : _money(shipping),
                    color: shipping == 0 ? _success : _muted,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: _ink,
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
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: _ink,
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
                FilledButton.icon(
                  key: const ValueKey('checkout-button'),
                  onPressed: items.isEmpty
                      ? null
                      : () => bus.emit(node, 'checkout', {
                          'total': total,
                          'count': count,
                        }),
                  style: FilledButton.styleFrom(
                    backgroundColor: _brand,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.lock_outline, size: 16),
                  label: const Text(
                    'Finalizar compra',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
                if (items.isNotEmpty)
                  TextButton(
                    key: const ValueKey('clear-cart-button'),
                    onPressed: () => bus.emit(node, 'clear_cart', {}),
                    child: const Text(
                      'Limpar carrinho',
                      style: TextStyle(fontSize: 11.5, color: _muted),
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

Widget _totalRow(String label, String value, {Color color = _muted}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 1.5),
    child: Row(
      children: [
        Text(label, style: TextStyle(fontSize: 11.5, color: color)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: color,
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
          _productImage(
            context,
            item['image']?.toString(),
            size: 36,
            radius: 8,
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
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                        ),
                      ),
                    ),
                    _QtyButton(
                      key: ValueKey('remove-$id'),
                      icon: Icons.delete_outline,
                      tooltip: 'Remover do carrinho',
                      color: _danger,
                      onTap: () =>
                          bus.emit(node, 'remove_from_cart', {'id': id}),
                    ),
                  ],
                ),
                Text(
                  '${_money(price)} / un.',
                  style: const TextStyle(fontSize: 11, color: _muted),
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
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: _ink,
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
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(8),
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
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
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
    this.color = _ink,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      iconSize: 16,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      icon: Icon(icon, color: color),
    );
  }
}
