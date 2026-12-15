import 'package:flutter/material.dart';

import '../services/seat_service.dart';
import 'combos_screen.dart';

/// Mapa interativo da sala com seleção de uma ou mais poltronas.
class SeatSelectionScreen extends StatefulWidget {
  const SeatSelectionScreen({
    super.key,
    required this.movieTitle,
    this.session = '',
  });

  final String movieTitle;
  final String session;

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  static const int _rows = 8;
  static const int _seatsPerRow = 6;

  final Set<String> _selecionados = <String>{};
  late Future<Set<String>> _ocupadosFuture;

  List<String> get seats => [
        for (var row = 0; row < _rows; row++)
          for (var seat = 1; seat <= _seatsPerRow; seat++)
            '${String.fromCharCode(65 + row)}$seat',
      ];

  @override
  void initState() {
    super.initState();
    _ocupadosFuture =
        SeatService.obterAssentosOcupados(widget.movieTitle);
  }

  void _alternar(String seat) {
    setState(() {
      if (_selecionados.contains(seat)) {
        _selecionados.remove(seat);
      } else {
        _selecionados.add(seat);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escolha seus Assentos'),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Semantics(
              label: 'Ilustração da tela do cinema',
              child: Container(
                padding: const EdgeInsets.all(12),
                width: double.infinity,
                color: Colors.grey[300],
                child: const Text(
                  'TELA DO CINEMA',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            if (widget.session.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Sessão: ${widget.session}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            const Text(
              'Toque em quantas poltronas quiser',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: FutureBuilder<Set<String>>(
                future: _ocupadosFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final ocupados = snapshot.data ?? <String>{};

                  return GridView.builder(
                    key: const Key('seat_grid'),
                    // Colunas fixas: fileiras alinhadas em qualquer celular.
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 6,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 1.0,
                    ),
                    itemCount: seats.length,
                    itemBuilder: (context, index) {
                      final seat = seats[index];
                      final isOccupied = ocupados.contains(seat);
                      final isSelected = _selecionados.contains(seat);

                      final color = isOccupied
                          ? Colors.grey[400]
                          : isSelected
                              ? Colors.green
                              : Colors.blue[200];

                      return Semantics(
                        button: true,
                        enabled: !isOccupied,
                        label: 'Assento $seat',
                        hint: isOccupied
                            ? 'Ocupado'
                            : isSelected
                                ? 'Selecionado'
                                : 'Disponível para seleção',
                        child: GestureDetector(
                          key: Key('seat_$seat'),
                          onTap: isOccupied ? null : () => _alternar(seat),
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              seat,
                              style: TextStyle(
                                color: isOccupied
                                    ? Colors.grey[700]
                                    : isSelected
                                        ? Colors.white
                                        : Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            if (_selecionados.isNotEmpty)
              Semantics(
                liveRegion: true,
                child: Text(
                  'Assentos: ${_selecionados.toList()..sort()}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                key: const Key('advance_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[900],
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 54),
                ),
                onPressed: _selecionados.isEmpty
                    ? null
                    : () {
                        final seatsSelecionados = _selecionados.toList()
                          ..sort();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CombosScreen(
                              movieTitle: widget.movieTitle,
                              seats: seatsSelecionados,
                              session: widget.session,
                            ),
                          ),
                        );
                      },
                child: Text(
                  _selecionados.isEmpty
                      ? 'Selecione os Assentos'
                      : 'Avançar com ${_selecionados.length} assento(s)',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
