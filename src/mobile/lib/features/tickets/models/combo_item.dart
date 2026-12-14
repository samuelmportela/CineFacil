/// Item opcional vendido junto com o ingresso (pipoca, bebida, doce etc.).
class ComboItem {
  const ComboItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.emoji,
  });

  final String id;
  final String name;
  final String description;
  final double price;
  final String emoji;

  /// Catálogo disponível na tela de combos.
  static const List<ComboItem> itens = <ComboItem>[
    ComboItem(
      id: 'pipoca',
      name: 'Pipoca Grande',
      description: 'Pipoca quentinha para compartilhar',
      price: 18.0,
      emoji: '🍿',
    ),
    ComboItem(
      id: 'refrigerante',
      name: 'Refrigerante 500ml',
      description: 'Bebida gelada',
      price: 8.0,
      emoji: '🥤',
    ),
    ComboItem(
      id: 'chocolate',
      name: 'Chocolate',
      description: 'Tablete de chocolate',
      price: 9.0,
      emoji: '🍫',
    ),
    ComboItem(
      id: 'salgadinho',
      name: 'Salgadinho',
      description: 'Batata frita crocante',
      price: 12.0,
      emoji: '🥔',
    ),
    ComboItem(
      id: 'combo_casal',
      name: 'Combo Casal',
      description: '2 pipocas + 2 refrigerantes',
      price: 35.0,
      emoji: '🎟️',
    ),
  ];

  static ComboItem? porId(String id) {
    for (final item in itens) {
      if (item.id == id) return item;
    }
    return null;
  }

  static double total(Map<String, int> quantidades) {
    var total = 0.0;
    for (final item in itens) {
      final quantidade = quantidades[item.id] ?? 0;
      if (quantidade > 0) total += item.price * quantidade;
    }
    return total;
  }

  static String formatarMoeda(double valor) =>
      'R\$ ${valor.toStringAsFixed(2).replaceFirst('.', ',')}';
}
