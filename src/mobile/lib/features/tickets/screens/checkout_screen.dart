import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/errors/app_exception.dart';
import '../models/combo_item.dart';
import '../models/ticket.dart';
import '../providers/ticket_provider.dart';
import '../services/seat_service.dart';

/// Resumo da compra (vários ingressos + combos) e confirmação do pagamento.
class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({
    super.key,
    required this.movieTitle,
    required this.seats,
    required this.combos,
    required this.total,
    this.session = '',
  });

  final String movieTitle;
  final List<String> seats;
  final Map<String, int> combos;
  final double total;
  final String session;

  String get _combosResumo {
    final partes = <String>[];
    for (final item in ComboItem.itens) {
      final quantidade = combos[item.id] ?? 0;
      if (quantidade > 0) {
        partes.add('${quantidade}x ${item.name}');
      }
    }
    return partes.isEmpty ? 'Nenhum' : partes.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resumo do Pedido'),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: const Text(
                'Confirme os dados da sua compra:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: MergeSemantics(
                  child: Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Filme: $movieTitle',
                              style: const TextStyle(fontSize: 16)),
                          const SizedBox(height: 8),
                          Text('Assentos: ${seats.join(', ')}',
                              style: const TextStyle(fontSize: 16)),
                          if (session.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text('Sessão: $session',
                                style: const TextStyle(fontSize: 16)),
                          ],
                          const SizedBox(height: 8),
                          Text('Combos: $_combosResumo',
                              style: const TextStyle(fontSize: 16)),
                          const SizedBox(height: 8),
                          Text(
                            'Quantidade: ${seats.length} ingresso(s)',
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Valor Total: ${ComboItem.formatarMoeda(total)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                key: const Key('confirm_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 54),
                ),
                onPressed: () async {
                  // Tratamento de entrada inválida: nunca salva uma compra sem poltrona.
                  if (seats.isEmpty ||
                      seats.any((seat) => !Ticket.isValidSeat(seat))) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Erro: Selecione uma poltrona antes de comprar.',
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  // Captura as dependências do BuildContext antes de qualquer await.
                  final messenger = ScaffoldMessenger.of(context);
                  final navigator = Navigator.of(context);
                  final ticketProvider = context.read<TicketProvider>();

                  // Revalidação: outro pedido pode ter ocupado o assento.
                  final ocupados =
                      await SeatService.obterAssentosOcupados(movieTitle);
                  final conflito = seats.where(ocupados.contains).toList();
                  if (conflito.isNotEmpty && navigator.mounted) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          'Assento(s) já vendido(s): ${conflito.join(', ')}',
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Processando sua compra...'),
                      duration: Duration(seconds: 1),
                      backgroundColor: Colors.black87,
                    ),
                  );

                  await Future.delayed(const Duration(seconds: 1));

                  final agora = DateTime.now();
                  final ingressos = <Ticket>[
                    for (var i = 0; i < seats.length; i++)
                      Ticket(
                        id: '${agora.millisecondsSinceEpoch}_$i',
                        movieTitle: movieTitle,
                        seat: seats[i],
                        purchasedAt: agora,
                        combos: Map<String, int>.from(combos),
                        session: session,
                      ),
                  ];

                  try {
                    await ticketProvider.adicionarIngressos(ingressos);
                  } on AppException catch (e) {
                    if (!navigator.mounted) return;
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(e.message),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  if (!navigator.mounted) return;

                  showDialog(
                    context: navigator.context,
                    builder: (dialogContext) {
                      return AlertDialog(
                        title: const Text('Compra Finalizada!'),
                        content: Text(
                          'Bom filme! ${ingressos.length} ingresso(s) '
                          'digital(is) gerado(s) com sucesso.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(dialogContext).pop();
                              navigator.popUntil((route) => route.isFirst);
                            },
                            child: const Text('Voltar ao Início'),
                          ),
                        ],
                      );
                    },
                  );
                },
                child: const Text('Confirmar Compra',
                    style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
