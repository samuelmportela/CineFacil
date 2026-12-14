import '../models/combo_item.dart';
import '../models/ticket.dart';
import 'ticket_service.dart';

/// Regras de disponibilidade e precificação das poltronas.
class SeatService {
  SeatService._();

  /// Poltronas já vendidas antes mesmo de qualquer compra no dispositivo.
  static const Set<String> assentosPreVendidos = <String>{
    'A3', 'B2', 'C5', 'D1', 'D6', 'E4', 'F2', 'G6', 'H3',
  };

  /// Poltronas ocupadas de um filme = pré-vendidas + ingressos já comprados
  /// para aquele mesmo filme e salvos no dispositivo.
  static Future<Set<String>> obterAssentosOcupados(String movieTitle) async {
    final ingressos = await TicketService.obterIngressos();
    final ocupados = <String>{...assentosPreVendidos};
    for (final ingresso in ingressos) {
      if (ingresso.movieTitle == movieTitle) {
        ocupados.add(ingresso.seat);
      }
    }
    return ocupados;
  }

  static double calcularTotal(
    int quantidadeIngressos,
    Map<String, int> combos,
  ) {
    return quantidadeIngressos * Ticket.precoIngresso + ComboItem.total(combos);
  }
}
