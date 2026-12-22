/// Catálogo de produtos e layout SDUI da loja de demonstração (tela de Eventos).
///
/// O layout é um JSON de nós renderizado pelo motor `schema_sdui`. Mantê-lo
/// separado do `SchemaRepository` da biblioteca evita que a demo de produção
/// (`dynamic_home_page`) mude junto com a vitrine de eventos.
library;

/// Produto da loja de demonstração.
class DemoProduct {
  const DemoProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.oldPrice,
    required this.image,
    required this.rating,
    required this.stock,
    this.badge,
  });

  final String id;
  final String name;
  final String category;
  final double price;
  final double oldPrice;
  final String image;
  final double rating;
  final int stock;
  final String? badge;

  /// Propriedades injetadas no nó `product_card` do layout.
  Map<String, dynamic> toNodeProperties() => {
    'productId': id,
    'name': name,
    'category': category,
    'price': price,
    'oldPrice': oldPrice,
    'image': image,
    'rating': rating,
    'stock': stock,
    if (badge != null) 'badge': badge,
  };
}

const List<DemoProduct> demoProducts = [
  DemoProduct(
    id: 'headphones',
    name: 'Fone UltraSound Pro',
    category: 'Áudio',
    price: 349.90,
    oldPrice: 499.90,
    image: 'assets/products/headphones.png',
    rating: 4.8,
    stock: 23,
    badge: '-30%',
  ),
  DemoProduct(
    id: 'smartwatch',
    name: 'Smartwatch Pulse 5',
    category: 'Wearables',
    price: 599.00,
    oldPrice: 749.00,
    image: 'assets/products/smartwatch.png',
    rating: 4.6,
    stock: 12,
    badge: 'NOVO',
  ),
  DemoProduct(
    id: 'sneakers',
    name: 'Tênis Run Coral',
    category: 'Calçados',
    price: 279.90,
    oldPrice: 359.90,
    image: 'assets/products/sneakers.png',
    rating: 4.4,
    stock: 38,
  ),
  DemoProduct(
    id: 'backpack',
    name: 'Mochila Urban 22L',
    category: 'Acessórios',
    price: 189.90,
    oldPrice: 239.90,
    image: 'assets/products/backpack.png',
    rating: 4.7,
    stock: 9,
  ),
  DemoProduct(
    id: 'camera',
    name: 'Câmera Snap X100',
    category: 'Fotografia',
    price: 1899.00,
    oldPrice: 2199.00,
    image: 'assets/products/camera.png',
    rating: 4.9,
    stock: 4,
    badge: 'TOP',
  ),
  DemoProduct(
    id: 'speaker',
    name: 'Caixa Boom Mini',
    category: 'Áudio',
    price: 159.90,
    oldPrice: 199.90,
    image: 'assets/products/speaker.png',
    rating: 4.3,
    stock: 31,
  ),
];

/// Layout da tela de teste do device: home de e-commerce navegável.
Map<String, dynamic> buildEcommerceLayout() {
  return {
    'id': 'store_root',
    'type': 'business_column',
    'properties': {'spacing': 14.0, 'lazy': true},
    'children': [
      {
        'id': 'store_hero',
        'type': 'store_hero',
        'properties': {
          'storeName': 'Flux Store',
          'tagline': 'Tecnologia e lifestyle com frete grátis',
          'heroImage': 'assets/banners/hero.png',
          'badge': 'OFERTAS DE VERÃO',
        },
      },
      {
        'id': 'section_products',
        'type': 'section_title',
        'properties': {
          'title': 'Mais vendidos',
          'subtitle': 'Adicione produtos ao carrinho',
          'badge': '6 itens',
        },
      },
      {
        'id': 'products_section',
        'type': 'business_column',
        'properties': {'spacing': 10.0},
        'children': [
          for (final product in demoProducts)
            {
              'id': 'product_${product.id}',
              'type': 'product_card',
              'properties': product.toNodeProperties(),
            },
        ],
      },
      {
        'id': 'section_cart',
        'type': 'section_title',
        'properties': {
          'title': 'Seu carrinho',
          'subtitle': 'Revise os itens antes de finalizar',
        },
      },
      {
        'id': 'cart_summary',
        'type': 'cart_summary',
        'properties': {'shipping': 0.0},
      },
    ],
  };
}
