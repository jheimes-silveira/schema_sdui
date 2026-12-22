import 'package:flutter/foundation.dart';

/// Um item dentro do carrinho de compras da loja de demonstração.
@immutable
class CartItem {
  const CartItem({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    this.quantity = 1,
  });

  final String id;
  final String name;
  final double price;
  final String image;
  final int quantity;

  double get subtotal => price * quantity;

  CartItem copyWith({int? quantity}) => CartItem(
    id: id,
    name: name,
    price: price,
    image: image,
    quantity: quantity ?? this.quantity,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'price': price,
    'image': image,
    'quantity': quantity,
    'subtotal': subtotal,
  };
}

/// Estado do carrinho de compras do device de demonstração.
///
/// Vive no host (tela de Eventos) e é sincronizado para o nó `cart_summary`
/// via overrides do motor SDUI. Mantém o estado fora da árvore de widgets
/// para que adicionar/remover produto não dependa de rebuild da tela inteira.
class CartController extends ChangeNotifier {
  final Map<String, CartItem> _items = {};
  double _discountPercent = 0;

  List<CartItem> get items => List.unmodifiable(_items.values);

  bool get isEmpty => _items.isEmpty;

  int get count => _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.values.fold(0.0, (sum, item) => sum + item.subtotal);

  double get discountPercent => _discountPercent;

  double get discount => subtotal * _discountPercent / 100;

  double get total => subtotal - discount;

  /// Adiciona uma unidade do produto (ou cria o item).
  void add({
    required String id,
    required String name,
    required double price,
    required String image,
  }) {
    final existing = _items[id];
    _items[id] = existing == null
        ? CartItem(id: id, name: name, price: price, image: image)
        : existing.copyWith(quantity: existing.quantity + 1);
    notifyListeners();
  }

  /// Versão tolerante usada pelo host a partir do payload de uma ação.
  bool addFromPayload(Object? payload) {
    if (payload is! Map) return false;
    final id = payload['id']?.toString();
    final name = payload['name']?.toString();
    final image = payload['image']?.toString() ?? '';
    final price = (payload['price'] as num?)?.toDouble();
    if (id == null || id.isEmpty || name == null || price == null) {
      return false;
    }
    add(id: id, name: name, price: price, image: image);
    return true;
  }

  void remove(String id) {
    if (_items.remove(id) != null) notifyListeners();
  }

  void increment(String id) {
    final item = _items[id];
    if (item == null) return;
    _items[id] = item.copyWith(quantity: item.quantity + 1);
    notifyListeners();
  }

  void decrement(String id) {
    final item = _items[id];
    if (item == null) return;
    if (item.quantity <= 1) {
      _items.remove(id);
    } else {
      _items[id] = item.copyWith(quantity: item.quantity - 1);
    }
    notifyListeners();
  }

  void applyDiscount(double percent) {
    final normalized = percent.clamp(0, 90).toDouble();
    if (normalized == _discountPercent) return;
    _discountPercent = normalized;
    notifyListeners();
  }

  void clear() {
    if (_items.isEmpty && _discountPercent == 0) return;
    _items.clear();
    _discountPercent = 0;
    notifyListeners();
  }

  /// Snapshot enviado ao nó `cart_summary` (dados renderizados pela UI).
  Map<String, dynamic> toJson() => {
    'items': _items.values.map((item) => item.toJson()).toList(),
    'count': count,
    'subtotal': subtotal,
    'discount': discount,
    'discountPercent': _discountPercent,
    'total': total,
    'isEmpty': isEmpty,
  };
}
