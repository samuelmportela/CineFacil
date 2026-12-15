/// Ingresso digital comprado pelo usuário.
///
/// É a unidade persistida localmente e usada como fonte para o QR Code.
class Ticket {
  const Ticket({
    required this.id,
    required this.movieTitle,
    required this.seat,
    required this.purchasedAt,
    this.combos = const <String, int>{},
    this.session = '',
  });

  /// Preço de um ingresso (sem combos).
  static const double precoIngresso = 30.0;

  final String id;
  final String movieTitle;
  final String seat;
  final DateTime purchasedAt;

  /// Quantidades de combos compradas junto com este ingresso (`id -> qtd`).
  final Map<String, int> combos;

  /// Sessão escolhida (data e horário), quando informada.
  final String session;

  factory Ticket.fromJson(Map<String, dynamic> json) {
    final rawCombos = json['combos'];
    final combos = <String, int>{};
    if (rawCombos is Map) {
      rawCombos.forEach((key, value) {
        combos[key.toString()] = value is num
            ? value.toInt()
            : int.tryParse(value.toString()) ?? 0;
      });
    }

    return Ticket(
      id: json['id']?.toString() ?? '',
      movieTitle: json['movieTitle']?.toString() ?? 'Filme desconhecido',
      seat: json['seat']?.toString() ?? '',
      purchasedAt: DateTime.tryParse(json['date']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      combos: combos,
      session: json['session']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'movieTitle': movieTitle,
        'seat': seat,
        'date': purchasedAt.toIso8601String(),
        'combos': combos,
        'session': session,
      };

  /// Conteúdo codificado no QR Code do ingresso.
  String get qrData => 'Filme: $movieTitle | Poltrona: $seat';

  /// Validação simples do formato de poltrona (letra + número).
  static bool isValidSeat(String seat) =>
      RegExp(r'^[A-Za-z][1-9][0-9]?$').hasMatch(seat.trim());
}
