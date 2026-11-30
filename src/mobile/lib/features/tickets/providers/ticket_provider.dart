import 'package:flutter/foundation.dart';

import '../models/ticket.dart';
import '../services/ticket_service.dart';

/// Estado global dos ingressos, compartilhado entre as telas via Provider.
class TicketProvider extends ChangeNotifier {
  List<Ticket> _ingressos = <Ticket>[];
  bool _carregando = false;

  List<Ticket> get ingressos => _ingressos;
  bool get carregando => _carregando;
  int get totalIngressos => _ingressos.length;

  TicketProvider() {
    carregarIngressos();
  }

  Future<void> carregarIngressos() async {
    _carregando = true;
    notifyListeners();
    try {
      _ingressos = await TicketService.obterIngressos();
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  Future<void> adicionarIngresso(Ticket ingresso) async {
    if (!Ticket.isValidSeat(ingresso.seat)) {
      throw ArgumentError.value(ingresso.seat, 'seat', 'Poltrona inválida.');
    }
    await TicketService.salvarIngresso(ingresso);
    await carregarIngressos();
  }

  Future<void> removerIngresso(String id) async {
    await TicketService.removerIngresso(id);
    await carregarIngressos();
  }
}
