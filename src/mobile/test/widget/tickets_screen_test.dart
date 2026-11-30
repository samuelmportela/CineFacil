import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/tickets/providers/ticket_provider.dart';
import 'package:mobile/features/tickets/screens/tickets_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _savedTickets = 'meus_ingressos';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{
      _savedTickets: <String>[
        '{"id":"1","movieTitle":"Filme A","seat":"A1","date":"2026-01-01T10:00:00.000Z"}',
        '{"id":"2","movieTitle":"Filme B","seat":"B2","date":"2026-01-02T10:00:00.000Z"}',
      ],
    });
  });

  Widget buildApp(TicketProvider provider) {
    return ChangeNotifierProvider<TicketProvider>.value(
      value: provider,
      child: const MaterialApp(home: TicketsScreen()),
    );
  }

  testWidgets('lists saved tickets with their QR payload', (tester) async {
    final provider = TicketProvider();
    await provider.carregarIngressos();

    await tester.pumpWidget(buildApp(provider));
    await tester.pumpAndSettle();

    expect(find.text('Meus Ingressos'), findsOneWidget);
    expect(find.text('Filme A'), findsOneWidget);
    expect(find.text('Poltrona: A1'), findsOneWidget);
    expect(find.text('Filme B'), findsOneWidget);
  });

  testWidgets('cancelling a ticket removes it from the list', (tester) async {
    final provider = TicketProvider();
    await provider.carregarIngressos();

    await tester.pumpWidget(buildApp(provider));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete).first);
    await tester.pumpAndSettle();

    expect(find.text('Filme A'), findsNothing);
    expect(find.text('Filme B'), findsOneWidget);
    expect(provider.totalIngressos, 1);
  });

  testWidgets('shows an empty state when there are no tickets', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final provider = TicketProvider();
    await provider.carregarIngressos();

    await tester.pumpWidget(buildApp(provider));
    await tester.pumpAndSettle();

    expect(find.text('Você ainda não possui ingressos.'), findsOneWidget);
  });
}
