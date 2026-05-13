class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String emoji;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.emoji,
  });
}

final List<Product> sampleProducts = [
  const Product(
    id: 'p1',
    name: 'Kape Barako',
    description: 'Sariwang beans mula Batangas',
    price: 299.00,
    emoji: '☕',
  ),
  const Product(
    id: 'p2',
    name: 'Bistek Tagalog Kit',
    description: 'Complete ingredients, 2 servings',
    price: 189.00,
    emoji: '🥩',
  ),
  const Product(
    id: 'p3',
    name: 'Pastillas de Leche',
    description: 'Handmade, 12 pcs per box',
    price: 149.00,
    emoji: '🍬',
  ),
  const Product(
    id: 'p4',
    name: 'Buko Pie',
    description: 'Classic Laguna style, large',
    price: 350.00,
    emoji: '🥧',
  ),
  const Product(
    id: 'p5',
    name: 'Dried Mangga',
    description: 'Sweet & ripe, 200g pack',
    price: 129.00,
    emoji: '🥭',
  ),
  const Product(
    id: 'p6',
    name: 'Pili Nut Brittle',
    description: 'Caramelized, Bicol pride',
    price: 175.00,
    emoji: '🌰',
  ),
  const Product(
    id: 'p7',
    name: 'Sukang Iloko',
    description: 'Artisanal cane vinegar, 250ml',
    price: 95.00,
    emoji: '🫙',
  ),
  const Product(
    id: 'p8',
    name: 'Barquillos',
    description: 'Crispy rolled wafer, Cebu style',
    price: 110.00,
    emoji: '🥐',
  ),
];
