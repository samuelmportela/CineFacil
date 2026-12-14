import 'package:flutter/material.dart';

import 'checkout_screen.dart';

/// Mapa interativo da sala com seleção de uma poltrona.
class SeatSelectionScreen extends StatefulWidget {
  const SeatSelectionScreen({super.key, required this.movieTitle});

  final String movieTitle;

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  String? selectedSeat;

  /// 8 fileiras (A-H) com 6 poltronas cada = 48 assentos.
  static const int _rows = 8;
  static const int _seatsPerRow = 6;

  /// Poltronas já vendidas, exibidas em cinza e não selecionáveis.
  static const Set<String> _occupied = <String>{
    'A3', 'B2', 'C5', 'D1', 'D6', 'E4', 'F2', 'G6', 'H3',
  };

  List<String> get seats => [
        for (var row = 0; row < _rows; row++)
          for (var seat = 1; seat <= _seatsPerRow; seat++)
            '${String.fromCharCode(65 + row)}$seat',
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escolha seu Assento'),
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
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                key: const Key('seat_grid'),
                // Colunas fixas: a fileira sempre alinhada em qualquer celular.
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1.0,
                ),
                itemCount: seats.length,
                itemBuilder: (context, index) {
                  final seat = seats[index];
                  final isOccupied = _occupied.contains(seat);
                  final isSelected = selectedSeat == seat;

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
                      onTap: isOccupied
                          ? null
                          : () => setState(() => selectedSeat = seat),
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
              ),
            ),
            if (selectedSeat != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  'Assento selecionado: $selectedSeat',
                  style: const TextStyle(
                    fontSize: 16,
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
                onPressed: selectedSeat == null
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CheckoutScreen(
                              movieTitle: widget.movieTitle,
                              seat: selectedSeat!,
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
    );
  }
}
