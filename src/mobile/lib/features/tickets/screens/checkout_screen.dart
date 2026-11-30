import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/errors/app_exception.dart';
import '../providers/ticket_provider.dart';
import '../models/ticket.dart';

/// Resumo da compra e confirmação do pagamento simulado.
class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({
    super.key,
    required this.movieTitle,
    required this.seat,
  });

  final String movieTitle;
  final String seat;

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
            MergeSemantics(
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
                      Text('Assento: $seat',
                          style: const TextStyle(fontSize: 16)),
                      const SizedBox(height: 8),
                      const Text(
                        'Valor Total: R\$ 30,00',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Spacer(),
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
                  if (!Ticket.isValidSeat(seat)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Erro: Selecione uma poltrona antes de comprar.'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  // Captura as dependências do BuildContext antes de qualquer await.
                  final messenger = ScaffoldMessenger.of(context);
                  final navigator = Navigator.of(context);
                  final ticketProvider = context.read<TicketProvider>();

                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Processando sua compra...'),
                      duration: Duration(seconds: 1),
                      backgroundColor: Colors.black87,
                    ),
                  );

                  await Future.delayed(const Duration(seconds: 1));

                  final ingresso = Ticket(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    movieTitle: movieTitle,
                    seat: seat,
                    purchasedAt: DateTime.now(),
                  );

                  try {
                    await ticketProvider.adicionarIngresso(ingresso);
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
                        content: const Text(
                          'Bom filme! Seu ingresso digital foi gerado com sucesso.',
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
