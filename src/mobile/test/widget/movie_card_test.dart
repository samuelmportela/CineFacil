import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/movies/models/movie.dart';
import 'package:mobile/features/movies/widgets/movie_card.dart';

Movie _movie() => Movie.fromTmdb(<String, dynamic>{
      'id': 0, // evita buscar detalhes na API durante o teste
      'title': 'Filme do Card',
      'overview': 'Sinopse de teste.',
      'vote_average': 7.0,
      'release_date': '2026-03-01',
    });

void main() {
  testWidgets('renders the movie details in the card', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: MovieCard(movie: _movie())),
    ));

    expect(find.text('Filme do Card'), findsOneWidget);
    expect(find.textContaining('Nota TMDB:'), findsOneWidget);
    expect(find.textContaining('Lançamento:'), findsOneWidget);
    expect(find.textContaining('Classificação: Livre'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward_ios), findsOneWidget);
  });

  testWidgets('tapping the card opens the detail screen', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: MovieCard(movie: _movie())),
    ));

    await tester.tap(find.byType(ListTile));
    await tester.pumpAndSettle();

    expect(find.text('Selecionar Assentos'), findsOneWidget);
    expect(find.text('Sinopse'), findsOneWidget);
    expect(find.text('Sinopse de teste.'), findsOneWidget);
  });
}
