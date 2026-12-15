import 'package:flutter/material.dart';

import '../models/combo_item.dart';
import '../models/ticket.dart';
import '../services/seat_service.dart';
import 'checkout_screen.dart';

/// Etapa opcional de compra de pipoca, doces, bebidas e combos.
class CombosScreen extends StatefulWidget {
  const CombosScreen({
    super.key,
    required this.movieTitle,
    required this.seats,
    this.session = '',
  });

  final String movieTitle;
  final List<String> seats;
  final String session;

  @override
  State<CombosScreen> createState() => _CombosScreenState();
}

class _CombosScreenState extends State<CombosScreen> {
  final Map<String, int> _quantidades = <String, int>{};

  double get _total => SeatService.calcularTotal(widget.seats.length, _quantidades);

  void _alterar(String id, int delta) {
    setState(() {
      final nova = (_quantidades[id] ?? 0) + delta;
      if (nova <= 0) {
        _quantidades.remove(id);
      } else {
        _quantidades[id] = nova;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Combos e Bebidas'),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              '${widget.seats.length} ingresso(s) • ${ComboItem.formatarMoeda(Ticket.precoIngresso * widget.seats.length)}',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Quer levar algo para a sessão? (opcional)',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: ComboItem.itens.length,
              itemBuilder: (context, index) {
                final item = ComboItem.itens[index];
                final quantidade = _quantidades[item.id] ?? 0;

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Text(item.emoji, style: const TextStyle(fontSize: 30)),
                    title: Text(item.name,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      '${item.description}\n${ComboItem.formatarMoeda(item.price)}',
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          key: Key('combo_${item.id}_remove'),
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: quantidade == 0
                              ? null
                              : () => _alterar(item.id, -1),
                        ),
                        Semantics(
                          label: 'Quantidade de ${item.name}: $quantidade',
                          child: Text(
                            '$quantidade',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          key: Key('combo_${item.id}_add'),
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () => _alterar(item.id, 1),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total:', style: TextStyle(fontSize: 16)),
                    Text(
                      ComboItem.formatarMoeda(_total),
                      key: const Key('combos_total'),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    key: const Key('combos_advance'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[900],
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 54),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CheckoutScreen(
                            movieTitle: widget.movieTitle,
                            seats: widget.seats,
                            combos: Map<String, int>.from(_quantidades),
                            total: _total,
                            session: widget.session,
                          ),
                        ),
                      );
                    },
                    child: const Text('Avançar para o Pagamento',
                        style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
