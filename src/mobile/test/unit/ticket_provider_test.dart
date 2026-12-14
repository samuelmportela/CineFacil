import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/tickets/models/ticket.dart';
import 'package:mobile/features/tickets/providers/ticket_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Ticket _ticket({String id = '1', String seat = 'A1'}) => Ticket(
      id: id,
      movieTitle: 'Filme Teste',
      seat: seat,
      purchasedAt: DateTime.now(),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('starts with an empty list', () async {
    final provider = TicketProvider();
    await provider.carregarIngressos();

    expect(provider.ingressos, isEmpty);
    expect(provider.totalIngressos, 0);
    expect(provider.carregando, isFalse);
  });

  test('adding a ticket updates the count and notifies listeners', () async {
    final provider = TicketProvider();
    await provider.carregarIngressos();

    var notifications = 0;
    provider.addListener(() => notifications++);

    await provider.adicionarIngresso(_ticket());

    expect(provider.totalIngressos, 1);
    expect(provider.ingressos.single.seat, 'A1');
    expect(notifications, greaterThan(0));
  });

  test('adding several tickets at once updates the count', () async {
    final provider = TicketProvider();
    await provider.carregarIngressos();

    await provider.adicionarIngressos(<Ticket>[
      _ticket(id: '1', seat: 'A1'),
      _ticket(id: '2', seat: 'A2'),
    ]);

    expect(provider.totalIngressos, 2);
  });

  test('removing a ticket updates the shared state', () async {
    final provider = TicketProvider();
    await provider.carregarIngressos();
    await provider.adicionarIngresso(_ticket());

    await provider.removerIngresso('1');

    expect(provider.totalIngressos, 0);
    expect(provider.ingressos, isEmpty);
  });

  test('rejects an invalid seat without persisting it', () async {
    final provider = TicketProvider();
    await provider.carregarIngressos();

    expect(
      () => provider.adicionarIngresso(_ticket(seat: '')),
      throwsArgumentError,
    );
    expect(provider.totalIngressos, 0);
  });
}
