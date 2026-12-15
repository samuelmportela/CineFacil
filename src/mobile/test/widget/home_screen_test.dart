import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/errors/app_exception.dart';
import 'package:mobile/features/location/services/location_service.dart';
import 'package:mobile/features/movies/models/genre.dart';
import 'package:mobile/features/movies/models/movie.dart';
import 'package:mobile/features/movies/screens/home_screen.dart';
import 'package:mobile/features/movies/services/tmdb_service.dart';
import 'package:mobile/features/tickets/providers/ticket_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeTmdbService extends TmdbService {
  FakeTmdbService({this.filmes, this.erro})
      : super(apiKey: 'test_key', enableLogs: false);

  final List<Movie>? filmes;
  final Object? erro;

  @override
  Future<List<Movie>> obterFilmesEmCartaz() async {
    if (erro != null) throw erro!;
    return filmes ?? <Movie>[];
  }

  @override
  Future<List<Genre>> obterGeneros() async => const <Genre>[
        Genre(id: 28, name: 'Ação'),
        Genre(id: 35, name: 'Comédia'),
      ];
}

class FakeLocationService extends LocationService {
  const FakeLocationService(this.cidade);

  final String cidade;

  @override
  Future<String> obterCidadeAtual() async => cidade;
}

Widget _wrap(HomeScreen home) {
  return ChangeNotifierProvider(
    create: (_) => TicketProvider(),
    child: MaterialApp(home: home),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets('shows loading, city and movies from the catalog', (tester) async {
    final filme = Movie.fromTmdb(<String, dynamic>{
      'id': 1,
      'title': 'Filme da API',
      'vote_average': 9.0,
    });

    await tester.pumpWidget(_wrap(HomeScreen(
      tmdbService: FakeTmdbService(filmes: <Movie>[filme]),
      locationService: const FakeLocationService('Goiânia'),
    )));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('CineFácil - Em Cartaz'), findsOneWidget);
    expect(find.text('Goiânia'), findsOneWidget);
    expect(find.text('Filme da API'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('shows the error message returned by the service', (tester) async {
    await tester.pumpWidget(_wrap(HomeScreen(
      tmdbService: FakeTmdbService(erro: const AppException('Sem conexão')),
      locationService: const FakeLocationService('Goiânia'),
    )));

    await tester.pumpAndSettle();

    expect(find.text('Sem conexão'), findsOneWidget);
  });

  testWidgets('shows an empty state when the catalog has no movies',
      (tester) async {
    await tester.pumpWidget(_wrap(HomeScreen(
      tmdbService: FakeTmdbService(filmes: <Movie>[]),
      locationService: const FakeLocationService('Goiânia'),
    )));

    await tester.pumpAndSettle();

    expect(find.text('Nenhum filme em cartaz no momento.'), findsOneWidget);
  });

  testWidgets('ticket counter reflects the global provider state', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'meus_ingressos': <String>[
        '{"id":"1","movieTitle":"Filme A","seat":"A1","date":"2026-01-01T10:00:00.000Z"}',
      ],
    });

    await tester.pumpWidget(_wrap(HomeScreen(
      tmdbService: FakeTmdbService(filmes: <Movie>[]),
      locationService: const FakeLocationService('Goiânia'),
    )));

    await tester.pumpAndSettle();

    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('search filters the movie list by title', (tester) async {
    final acao = Movie.fromTmdb(<String, dynamic>{
      'id': 1,
      'title': 'Filme de Ação',
      'genre_ids': <int>[28],
    });
    final comedia = Movie.fromTmdb(<String, dynamic>{
      'id': 2,
      'title': 'Filme de Comédia',
      'genre_ids': <int>[35],
    });

    await tester.pumpWidget(_wrap(HomeScreen(
      tmdbService: FakeTmdbService(filmes: <Movie>[acao, comedia]),
      locationService: const FakeLocationService('Goiânia'),
    )));
    await tester.pumpAndSettle();

    expect(find.text('Filme de Ação'), findsOneWidget);
    expect(find.text('Filme de Comédia'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('search_field')), 'comédia');
    await tester.pump();

    expect(find.text('Filme de Comédia'), findsOneWidget);
    expect(find.text('Filme de Ação'), findsNothing);
  });

  testWidgets('genre chip filters the movie list', (tester) async {
    final acao = Movie.fromTmdb(<String, dynamic>{
      'id': 1,
      'title': 'Filme de Ação',
      'genre_ids': <int>[28],
    });
    final comedia = Movie.fromTmdb(<String, dynamic>{
      'id': 2,
      'title': 'Filme de Comédia',
      'genre_ids': <int>[35],
    });

    await tester.pumpWidget(_wrap(HomeScreen(
      tmdbService: FakeTmdbService(filmes: <Movie>[acao, comedia]),
      locationService: const FakeLocationService('Goiânia'),
    )));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, 'Ação'));
    await tester.pump();

    expect(find.text('Filme de Ação'), findsOneWidget);
    expect(find.text('Filme de Comédia'), findsNothing);
  });
}
