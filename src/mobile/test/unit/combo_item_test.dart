import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/tickets/models/combo_item.dart';

void main() {
  group('ComboItem', () {
    test('catálogo tem pipoca, bebidas e doces', () {
      expect(ComboItem.itens.length, greaterThanOrEqualTo(5));
      expect(ComboItem.itens.map((i) => i.id), contains('pipoca'));
      expect(ComboItem.itens.map((i) => i.id), contains('refrigerante'));
      expect(ComboItem.itens.map((i) => i.id), contains('chocolate'));
    });

    test('busca item por id', () {
      expect(ComboItem.porId('pipoca')?.name, 'Pipoca Grande');
      expect(ComboItem.porId('inexistente'), isNull);
    });

    test('calcula total considerando as quantidades', () {
      expect(ComboItem.total(<String, int>{}), 0.0);
      expect(
        ComboItem.total(<String, int>{'pipoca': 1, 'refrigerante': 2}),
        34.0,
      );
    });

    test('formata valor em reais com virgula', () {
      expect(ComboItem.formatarMoeda(78.0), 'R\$ 78,00');
      expect(ComboItem.formatarMoeda(8.5), 'R\$ 8,50');
    });
  });
}
