import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/ticket.dart';

/// Persistência local dos ingressos usando `shared_preferences`.
///
/// Não guarda tokens nem dados sensíveis: apenas os dados do ingresso.
class TicketService {
  TicketService._();

  /// Chave única onde a lista serializada é armazenada no dispositivo.
  static const String storageKey = 'meus_ingressos';

  static Future<void> salvarIngresso(Ticket ingresso) async =>
      salvarIngressos(<Ticket>[ingresso]);

  /// Salva vários ingressos de uma só vez (compra multi-poltrona).
  static Future<void> salvarIngressos(List<Ticket> novosIngressos) async {
    final prefs = await SharedPreferences.getInstance();
    final ingressos = prefs.getStringList(storageKey) ?? <String>[];
    ingressos.addAll(novosIngressos.map((i) => jsonEncode(i.toJson())));
    await prefs.setStringList(storageKey, ingressos);
  }

  static Future<List<Ticket>> obterIngressos() async {
    final prefs = await SharedPreferences.getInstance();
    final ingressos = prefs.getStringList(storageKey) ?? <String>[];
    return ingressos
        .map((item) => Ticket.fromJson(jsonDecode(item) as Map<String, dynamic>))
        .toList();
  }

  static Future<void> removerIngresso(String id) async {
    final ingressos = await obterIngressos();
    ingressos.removeWhere((ingresso) => ingresso.id == id);
    await _salvarLista(ingressos);
  }

  static Future<void> atualizarIngresso(String id, String novaPoltrona) async {
    final ingressos = await obterIngressos();
    for (var i = 0; i < ingressos.length; i++) {
      final ingresso = ingressos[i];
      if (ingresso.id == id) {
        ingressos[i] = Ticket(
          id: ingresso.id,
          movieTitle: ingresso.movieTitle,
          seat: novaPoltrona,
          purchasedAt: ingresso.purchasedAt,
        );
      }
    }
    await _salvarLista(ingressos);
  }

  static Future<void> _salvarLista(List<Ticket> ingressos) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      storageKey,
      ingressos.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }
}
