import '../../../core/config/env_config.dart';

/// Modelo imutável que representa um filme retornado pela API do TMDB.
///
/// Concentra a adaptação do JSON externo para o domínio do aplicativo,
/// deixando as telas livres de conversões e verificações de nulidade.
class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.voteAverage,
    required this.releaseDate,
    required this.adult,
    required this.genreIds,
  });

  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final double voteAverage;
  final String releaseDate;
  final bool adult;
  final List<int> genreIds;

  factory Movie.fromTmdb(Map<String, dynamic> json) {
    return Movie(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? 'Sem título',
      overview: json['overview'] as String? ?? 'Sinopse não disponível.',
      posterPath: json['poster_path'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      releaseDate: json['release_date'] as String? ?? '',
      adult: json['adult'] as bool? ?? false,
      genreIds: (json['genre_ids'] as List<dynamic>?)
              ?.map((id) => (id as num).toInt())
              .toList() ??
          <int>[],
    );
  }

  /// URL HTTPS do pôster em alta resolução, ou `null` quando indisponível.
  String? get posterUrl {
    if (posterPath == null || posterPath!.isEmpty) return null;
    return '${EnvConfig.tmdbImageBaseUrl}/w500$posterPath';
  }

  /// URL HTTPS do pôster em miniatura usada nos cards da lista.
  String? get thumbnailUrl {
    if (posterPath == null || posterPath!.isEmpty) return null;
    return '${EnvConfig.tmdbImageBaseUrl}/w92$posterPath';
  }

  String get voteLabel => 'Nota TMDB: ${voteAverage.toStringAsFixed(1)}';

  String get releaseLabel => releaseDate.isEmpty
      ? 'Lançamento: não informado'
      : 'Lançamento: $releaseDate';

  String get ratingLabel => adult ? '18' : 'Livre';
}
