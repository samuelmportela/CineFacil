import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/movies/models/movie.dart';
import 'package:mobile/features/movies/models/movie_details.dart';
import 'package:mobile/features/movies/screens/movie_detail_screen.dart';
import 'package:mobile/features/tickets/screens/seat_selection_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Movie _movie() => Movie.fromTmdb(<String, dynamic>{
      'id': 0, // sem chamada de rede: os detalhes são injetados abaixo
      'title': 'Filme Teste',
      'overview': 'Sinopse de teste.',
      'vote_average': 7.0,
    });

const MovieDetails _detalhes = MovieDetails(
  trailerKey: 'abc123',
  elenco: <CastMember>[
    CastMember(name: 'Ator Teste', character: 'Herói'),
  ],
);

Widget buildApp() => MaterialApp(
      home: MovieDetailScreen(movie: _movie(), detalhes: _detalhes),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets('shows sessions, trailer and cast', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Escolha a sessão'), findsOneWidget);
    expect(find.text('Hoje'), findsOneWidget);
    expect(find.text('Amanhã'), findsOneWidget);
    expect(find.text('19:00'), findsOneWidget);
    expect(find.byKey(const Key('trailer_button')), findsOneWidget);
    expect(find.text('Ator Teste'), findsOneWidget);
    expect(find.text('Sinopse de teste.'), findsOneWidget);
  });

  testWidgets('passes the chosen session to the seat screen', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Amanhã'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Amanhã'));
    await tester.pump();

    await tester.ensureVisible(find.widgetWithText(ChoiceChip, '16:30'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ChoiceChip, '16:30'));
    await tester.pump();

    await tester.ensureVisible(find.byKey(const Key('detail_advance')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('detail_advance')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(find.text('Escolha seus Assentos'), findsOneWidget);
    final seatScreen = tester.widget<SeatSelectionScreen>(
      find.byType(SeatSelectionScreen),
    );
    expect(seatScreen.session, 'Amanhã 16:30');
  });
}
