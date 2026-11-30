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

  testWidgets('confirming a valid purchase saves the ticket and shows the dialog',
      (tester) async {
    final provider = await createProvider();
    await tester.pumpWidget(buildApp(
      provider,
      const CheckoutScreen(movieTitle: 'Filme X', seat: 'A1'),
    ));

    await tester.tap(find.byKey(const Key('confirm_button')));
    // A confirmação simula 1s de processamento antes de salvar e abrir o diálogo.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Compra Finalizada!'), findsOneWidget);
    expect(provider.totalIngressos, 1);
    expect(provider.ingressos.single.movieTitle, 'Filme X');
    expect(provider.ingressos.single.seat, 'A1');
  });

  testWidgets('blocks a purchase without a valid seat', (tester) async {
    final provider = await createProvider();
    await tester.pumpWidget(buildApp(
      provider,
      const CheckoutScreen(
        movieTitle: 'Filme X',
        seat: 'Nenhum assento selecionado',
      ),
    ));

    await tester.tap(find.byKey(const Key('confirm_button')));
    await tester.pump();

    expect(
      find.text('Erro: Selecione uma poltrona antes de comprar.'),
      findsOneWidget,
    );
    expect(provider.totalIngressos, 0);
  });
}
