/// Gênero de filme retornado pela API do TMDB.
class Genre {
  const Genre({required this.id, required this.name});

  final int id;
  final String name;

  factory Genre.fromTmdb(Map<String, dynamic> json) => Genre(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name'] as String? ?? 'Gênero',
      );
}
