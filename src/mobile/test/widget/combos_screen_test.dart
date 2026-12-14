import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/tickets/providers/ticket_provider.dart';
import 'package:mobile/features/tickets/screens/combos_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  Future<void> abrir(WidgetTester tester) async {
    final provider = TicketProvider();
    await provider.carregarIngressos();
    await tester.pumpWidget(
      ChangeNotifierProvider<TicketProvider>.value(
        value: provider,
        child: const MaterialApp(
          home: CombosScreen(
            movieTitle: 'Filme X',
            seats: <String>['A1', 'A2'],
          ),
        ),
      ),
    );
  }

  testWidgets('shows only the tickets total initially', (tester) async {
    await abrir(tester);

    expect(find.text('Combos e Bebidas'), findsOneWidget);
    expect(find.text('R\$ 60,00'), findsOneWidget);
  });

  testWidgets('adding and removing combos updates the total', (tester) async {
    await abrir(tester);

    await tester.tap(find.byKey(const Key('combo_pipoca_add')));
    await tester.tap(find.byKey(const Key('combo_refrigerante_add')));
    await tester.pump();

    expect(find.text('R\$ 86,00'), findsOneWidget);

    await tester.tap(find.byKey(const Key('combo_pipoca_remove')));
    await tester.pump();

    expect(find.text('R\$ 68,00'), findsOneWidget);
  });

  testWidgets('advances to checkout with the selected combos', (tester) async {
    await abrir(tester);

    await tester.tap(find.byKey(const Key('combo_pipoca_add')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('combos_advance')));
    await tester.pumpAndSettle();

    expect(find.text('Resumo do Pedido'), findsOneWidget);
    expect(find.text('Combos: 1x Pipoca Grande'), findsOneWidget);
    expect(find.text('Valor Total: R\$ 78,00'), findsOneWidget);
  });
}
