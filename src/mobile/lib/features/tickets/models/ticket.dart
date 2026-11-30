/// Ingresso digital comprado pelo usuário.
///
/// É a unidade persistida localmente e usada como fonte para o QR Code.
class Ticket {
  const Ticket({
    required this.id,
    required this.movieTitle,
    required this.seat,
    required this.purchasedAt,
  });

  final String id;
  final String movieTitle;
  final String seat;
  final DateTime purchasedAt;

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['id']?.toString() ?? '',
      movieTitle: json['movieTitle']?.toString() ?? 'Filme desconhecido',
      seat: json['seat']?.toString() ?? '',
      purchasedAt: DateTime.tryParse(json['date']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'movieTitle': movieTitle,
        'seat': seat,
        'date': purchasedAt.toIso8601String(),
      };

  /// Conteúdo codificado no QR Code do ingresso.
  String get qrData => 'Filme: $movieTitle | Poltrona: $seat';

  /// Validação simples do formato de poltrona (letra + número).
  static bool isValidSeat(String seat) =>
      RegExp(r'^[A-Za-z][1-9][0-9]?$').hasMatch(seat.trim());
}
