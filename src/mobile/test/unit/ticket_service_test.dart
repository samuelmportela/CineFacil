import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/tickets/models/ticket.dart';
import 'package:mobile/features/tickets/services/ticket_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Ticket _ticket(String id, {String seat = 'A1'}) => Ticket(
      id: id,
      movieTitle: 'Filme $id',
      seat: seat,
      purchasedAt: DateTime.parse('2026-01-01T10:00:00.000Z'),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('saves and reads tickets from local storage', () async {
    await TicketService.salvarIngresso(_ticket('1'));
    await TicketService.salvarIngresso(_ticket('2', seat: 'C3'));

    final ingressos = await TicketService.obterIngressos();

    expect(ingressos, hasLength(2));
    expect(ingressos.first.id, '1');
    expect(ingressos.last.seat, 'C3');
  });

  test('returns an empty list when nothing was saved', () async {
    expect(await TicketService.obterIngressos(), isEmpty);
  });

  test('removes a ticket by id', () async {
    await TicketService.salvarIngresso(_ticket('1'));
    await TicketService.salvarIngresso(_ticket('2'));

    await TicketService.removerIngresso('1');

    final ingressos = await TicketService.obterIngressos();
    expect(ingressos, hasLength(1));
    expect(ingressos.single.id, '2');
  });

  test('updates the seat of an existing ticket', () async {
    await TicketService.salvarIngresso(_ticket('1'));

    await TicketService.atualizarIngresso('1', 'D4');

    final ingressos = await TicketService.obterIngressos();
    expect(ingressos.single.seat, 'D4');
    expect(ingressos.single.movieTitle, 'Filme 1');
  });
}
