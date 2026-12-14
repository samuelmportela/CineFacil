import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/tickets/models/ticket.dart';
import 'package:mobile/features/tickets/services/seat_service.dart';
import 'package:mobile/features/tickets/services/ticket_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  Future<void> salvar(String movie, String seat) => TicketService.salvarIngresso(
        Ticket(
          id: '1',
          movieTitle: movie,
          seat: seat,
          purchasedAt: DateTime.now(),
        ),
      );

  test('includes pre-sold seats', () async {
    final ocupados = await SeatService.obterAssentosOcupados('Filme X');
    expect(ocupados, contains('A3'));
    expect(ocupados, contains('B2'));
  });

  test('includes seats purchased for the same movie', () async {
    await salvar('Filme X', 'A1');

    final ocupados = await SeatService.obterAssentosOcupados('Filme X');
    expect(ocupados, contains('A1'));
  });

  test('does not block seats bought for another movie', () async {
    await salvar('Filme Y', 'B4');

    final ocupados = await SeatService.obterAssentosOcupados('Filme X');
    expect(ocupados, isNot(contains('B4')));
  });

  test('calculates total for tickets plus combos', () {
    expect(SeatService.calcularTotal(2, const <String, int>{}), 60.0);
    expect(
      SeatService.calcularTotal(2, <String, int>{'pipoca': 1}),
      78.0,
    );
  });
}
