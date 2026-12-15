import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/env_config.dart';
import 'package:mobile/features/movies/models/movie.dart';

void main() {
  group('Movie.fromTmdb', () {
    test('converts a complete TMDB payload', () {
      final movie = Movie.fromTmdb(<String, dynamic>{
        'id': 42,
        'title': 'Filme Teste',
        'overview': 'Sinopse do filme.',
        'poster_path': '/capa.jpg',
        'vote_average': 7.5,
        'release_date': '2026-01-15',
        'adult': false,
        'genre_ids': <int>[28, 35],
      });

      expect(movie.id, 42);
      expect(movie.title, 'Filme Teste');
      expect(movie.overview, 'Sinopse do filme.');
      expect(movie.posterPath, '/capa.jpg');
      expect(movie.voteAverage, 7.5);
      expect(movie.releaseDate, '2026-01-15');
      expect(movie.adult, isFalse);
      expect(movie.genreIds, <int>[28, 35]);
    });

    test('uses safe defaults when fields are missing', () {
      final movie = Movie.fromTmdb(<String, dynamic>{});

      expect(movie.id, 0);
      expect(movie.title, 'Sem título');
      expect(movie.overview, 'Sinopse não disponível.');
      expect(movie.posterPath, isNull);
      expect(movie.voteAverage, 0.0);
      expect(movie.releaseDate, '');
      expect(movie.adult, isFalse);
    });

    test('builds HTTPS poster urls in two sizes', () {
      final movie = Movie.fromTmdb(<String, dynamic>{'poster_path': '/capa.jpg'});

      expect(movie.posterUrl, '${EnvConfig.tmdbImageBaseUrl}/w500/capa.jpg');
      expect(movie.thumbnailUrl, '${EnvConfig.tmdbImageBaseUrl}/w92/capa.jpg');
      expect(movie.posterUrl, startsWith('https://'));
      expect(movie.thumbnailUrl, startsWith('https://'));
    });

    test('returns null poster url when path is missing or empty', () {
      expect(Movie.fromTmdb(<String, dynamic>{}).posterUrl, isNull);
      expect(
        Movie.fromTmdb(<String, dynamic>{'poster_path': ''}).thumbnailUrl,
        isNull,
      );
    });

    test('formats vote, release and rating labels', () {
      final movie = Movie.fromTmdb(<String, dynamic>{
        'vote_average': 8.456,
        'release_date': '2026-02-01',
      });

      expect(movie.voteLabel, 'Nota TMDB: 8.5');
      expect(movie.releaseLabel, 'Lançamento: 2026-02-01');
      expect(movie.ratingLabel, 'Livre');

      expect(
        Movie.fromTmdb(<String, dynamic>{}).releaseLabel,
        'Lançamento: não informado',
      );
      expect(
        Movie.fromTmdb(<String, dynamic>{'adult': true}).ratingLabel,
        '18',
      );
    });
  });
}
