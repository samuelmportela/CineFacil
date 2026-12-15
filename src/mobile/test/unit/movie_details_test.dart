import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/movies/models/movie_details.dart';

void main() {
  test('extracts the YouTube trailer and the cast', () {
    final detalhes = MovieDetails.fromTmdb(<String, dynamic>{
      'videos': <String, dynamic>{
        'results': <dynamic>[
          <String, dynamic>{
            'site': 'YouTube',
            'type': 'Trailer',
            'key': 'abc123',
          },
        ],
      },
      'credits': <String, dynamic>{
        'cast': <dynamic>[
          <String, dynamic>{
            'name': 'Ator Um',
            'character': 'Herói',
            'profile_path': '/foto.jpg',
          },
          <String, dynamic>{'name': 'Atriz Dois'},
        ],
      },
    });

    expect(detalhes.trailerKey, 'abc123');
    expect(detalhes.trailerUrl, 'https://www.youtube.com/watch?v=abc123');
    expect(detalhes.elenco, hasLength(2));
    expect(detalhes.elenco.first.name, 'Ator Um');
    expect(detalhes.elenco.first.profilePath, '/foto.jpg');
    expect(detalhes.elenco.last.character, '');
  });

  test('handles missing trailer and cast gracefully', () {
    final detalhes = MovieDetails.fromTmdb(<String, dynamic>{});

    expect(detalhes.trailerKey, isNull);
    expect(detalhes.trailerUrl, isNull);
    expect(detalhes.elenco, isEmpty);
  });
}
