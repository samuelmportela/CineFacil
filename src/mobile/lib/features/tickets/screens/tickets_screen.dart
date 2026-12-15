import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/combo_item.dart';
import '../providers/ticket_provider.dart';

String _descreverCombos(Map<String, int> combos) {
  final partes = <String>[];
  for (final item in ComboItem.itens) {
    final quantidade = combos[item.id] ?? 0;
    if (quantidade > 0) partes.add('${quantidade}x ${item.name}');
  }
  return partes.join(', ');
}

/// Lista dos ingressos digitais salvos no dispositivo.
class TicketsScreen extends StatelessWidget {
  const TicketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus Ingressos'),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      body: Consumer<TicketProvider>(
        builder: (context, ticketProvider, child) {
          if (ticketProvider.carregando) {
            return const Center(child: CircularProgressIndicator());
          }

          if (ticketProvider.ingressos.isEmpty) {
            return const Center(child: Text('Você ainda não possui ingressos.'));
          }

          return ListView.builder(
            itemCount: ticketProvider.ingressos.length,
            itemBuilder: (context, index) {
              final ingresso = ticketProvider.ingressos[index];

              return Card(
                margin: const EdgeInsets.all(12),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        ingresso.movieTitle,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text('Poltrona: ${ingresso.seat}',
                          style: const TextStyle(fontSize: 16)),
                      if (ingresso.session.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            'Sessão: ${ingresso.session}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                      if (ingresso.combos.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Combos: ${_descreverCombos(ingresso.combos)}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.green,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      QrImageView(
                        data: ingresso.qrData,
                        version: QrVersions.auto,
                        size: 150.0,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          ticketProvider.removerIngresso(ingresso.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Ingresso cancelado com sucesso.')),
                          );
                        },
                        icon: const Icon(Icons.delete),
                        label: const Text('Cancelar Ingresso'),
                        style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.red),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
