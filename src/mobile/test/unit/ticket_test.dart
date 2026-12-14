import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/tickets/models/ticket.dart';

void main() {
  group('Ticket', () {
    test('serializes and restores all fields', () {
      final ticket = Ticket(
        id: '123',
        movieTitle: 'Filme Teste',
        seat: 'B2',
        purchasedAt: DateTime.parse('2026-01-01T10:00:00.000Z'),
      );

      final json = ticket.toJson();
      final restored = Ticket.fromJson(json);

      expect(json['id'], '123');
      expect(json['seat'], 'B2');
      expect(restored.id, ticket.id);
      expect(restored.movieTitle, ticket.movieTitle);
      expect(restored.seat, ticket.seat);
      expect(restored.purchasedAt.toIso8601String(),
          ticket.purchasedAt.toIso8601String());
    });

    test('uses defaults for incomplete legacy data', () {
      final ticket = Ticket.fromJson(<String, dynamic>{'movieTitle': 'Filme'});

      expect(ticket.id, '');
      expect(ticket.movieTitle, 'Filme');
      expect(ticket.seat, '');
      expect(ticket.purchasedAt, DateTime.fromMillisecondsSinceEpoch(0));
    });

    test('preserves combos when serializing', () {
      final ticket = Ticket(
        id: '1',
        movieTitle: 'Filme Teste',
        seat: 'A1',
        purchasedAt: DateTime.parse('2026-01-01T10:00:00.000Z'),
        combos: <String, int>{'pipoca': 2, 'refrigerante': 1},
      );

      final restored = Ticket.fromJson(ticket.toJson());

      expect(restored.combos['pipoca'], 2);
      expect(restored.combos['refrigerante'], 1);
    });

    test('generates the QR Code payload', () {
      final ticket = Ticket(
        id: '1',
        movieTitle: 'Filme Teste',
        seat: 'A1',
        purchasedAt: DateTime.now(),
      );

      expect(ticket.qrData, 'Filme: Filme Teste | Poltrona: A1');
    });
  });

  group('Ticket.isValidSeat', () {
    test('accepts seats with letter and number', () {
      expect(Ticket.isValidSeat('A1'), isTrue);
      expect(Ticket.isValidSeat('c12'), isTrue);
      expect(Ticket.isValidSeat(' B3 '), isTrue);
    });

    test('rejects empty, malformed or default values', () {
      for (final seat in <String>[
        '',
        'A',
        '1A',
        'A0',
        'Nenhum assento selecionado',
      ]) {
        expect(Ticket.isValidSeat(seat), isFalse, reason: seat);
      }
    });
  });
}
