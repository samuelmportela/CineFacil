import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/tickets/providers/ticket_provider.dart';
import 'package:mobile/features/tickets/screens/checkout_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  Future<TicketProvider> createProvider() async {
    final provider = TicketProvider();
    await provider.carregarIngressos();
    return provider;
  }

  Widget buildApp(TicketProvider provider, Widget child) {
    return ChangeNotifierProvider<TicketProvider>.value(
      value: provider,
      child: MaterialApp(home: child),
    );
  }

  CheckoutScreen checkout({
    List<String> seats = const <String>['A1', 'A2'],
    Map<String, int> combos = const <String, int>{},
    double total = 60.0,
  }) {
    return CheckoutScreen(
      movieTitle: 'Filme X',
      seats: seats,
      combos: combos,
      total: total,
    );
  }

  testWidgets('confirming saves one ticket per seat with combos', (tester) async {
    final provider = await createProvider();
    await tester.pumpWidget(buildApp(
      provider,
      checkout(combos: <String, int>{'pipoca': 1}, total: 78.0),
    ));

    expect(find.text('Assentos: A1, A2'), findsOneWidget);
    expect(find.text('Combos: 1x Pipoca Grande'), findsOneWidget);
    expect(find.text('Valor Total: R\$ 78,00'), findsOneWidget);

    await tester.tap(find.byKey(const Key('confirm_button')));
    // A confirmação simula 1s de processamento antes de salvar e abrir o diálogo.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Compra Finalizada!'), findsOneWidget);
    expect(provider.totalIngressos, 2);
    expect(provider.ingressos.map((i) => i.seat), containsAll(<String>['A1', 'A2']));
    expect(provider.ingressos.first.combos['pipoca'], 1);
  });

  testWidgets('blocks a purchase without a valid seat', (tester) async {
    final provider = await createProvider();
    await tester.pumpWidget(buildApp(
      provider,
      checkout(seats: const <String>['Nenhum assento selecionado']),
    ));

    await tester.tap(find.byKey(const Key('confirm_button')));
    await tester.pump();

    expect(
      find.text('Erro: Selecione uma poltrona antes de comprar.'),
      findsOneWidget,
    );
    expect(provider.totalIngressos, 0);
  });

  testWidgets('blocks buying a seat that was already sold', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'meus_ingressos': <String>[
        '{"id":"1","movieTitle":"Filme X","seat":"A1","date":"2026-01-01T10:00:00.000Z"}',
      ],
    });
    final provider = await createProvider();
    await tester.pumpWidget(buildApp(provider, checkout()));

    await tester.tap(find.byKey(const Key('confirm_button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Assento(s) já vendido(s): A1'), findsOneWidget);
    expect(provider.totalIngressos, 1);
  });
}
