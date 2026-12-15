import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/errors/app_exception.dart';
import 'package:mobile/features/movies/services/tmdb_service.dart';

/// Adapter que devolve respostas fixas, sem abrir conexão com a internet.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter({required this.payload, this.statusCode = 200});

  final Object payload;
  final int statusCode;
  RequestOptions? lastOptions;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastOptions = options;
    return ResponseBody.fromString(
      jsonEncode(payload),
      statusCode,
      headers: <String, List<String>>{
        'content-type': <String>['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('TmdbService.obterFilmesEmCartaz', () {
    test('parses the results and injects credentials into the request', () async {
      final adapter = FakeAdapter(payload: <String, dynamic>{
        'results': <dynamic>[
          <String, dynamic>{'id': 1, 'title': 'Filme A', 'vote_average': 8.0},
          <String, dynamic>{'id': 2, 'title': 'Filme B'},
        ],
      });
      final dio = Dio()..httpClientAdapter = adapter;
      final service = TmdbService(dio: dio, apiKey: 'test_key', enableLogs: false);

      final filmes = await service.obterFilmesEmCartaz();

      expect(filmes, hasLength(2));
      expect(filmes.first.title, 'Filme A');
      expect(filmes.first.voteAverage, 8.0);
      expect(adapter.lastOptions!.path, '/movie/now_playing');
      expect(adapter.lastOptions!.queryParameters['api_key'], 'test_key');
      expect(adapter.lastOptions!.queryParameters['language'], 'pt-BR');
      expect(adapter.lastOptions!.queryParameters['page'], 1);
    });

    test('returns an empty list when the API has no results', () async {
      final adapter = FakeAdapter(payload: <String, dynamic>{});
      final service = TmdbService(
        dio: Dio()..httpClientAdapter = adapter,
        apiKey: 'test_key',
        enableLogs: false,
      );

      expect(await service.obterFilmesEmCartaz(), isEmpty);
    });

    test('converts HTTP errors into AppException', () async {
      final adapter = FakeAdapter(
        payload: <String, dynamic>{'message': 'Internal Server Error'},
        statusCode: 500,
      );
      final service = TmdbService(
        dio: Dio()..httpClientAdapter = adapter,
        apiKey: 'test_key',
        enableLogs: false,
      );

      expect(
        service.obterFilmesEmCartaz(),
        throwsA(isA<AppException>()),
      );
    });
  });

  group('TmdbService dados complementares', () {
    test('loads genres for the filters', () async {
      final adapter = FakeAdapter(payload: <String, dynamic>{
        'genres': <dynamic>[
          <String, dynamic>{'id': 28, 'name': 'Ação'},
          <String, dynamic>{'id': 35, 'name': 'Comédia'},
        ],
      });
      final service = TmdbService(
        dio: Dio()..httpClientAdapter = adapter,
        apiKey: 'test_key',
        enableLogs: false,
      );

      final generos = await service.obterGeneros();

      expect(generos, hasLength(2));
      expect(generos.first.name, 'Ação');
      expect(adapter.lastOptions!.path, '/genre/movie/list');
    });

    test('loads trailer and cast in a single request', () async {
      final adapter = FakeAdapter(payload: <String, dynamic>{
        'videos': <String, dynamic>{
          'results': <dynamic>[
            <String, dynamic>{
              'site': 'YouTube',
              'type': 'Trailer',
              'key': 'xyz',
            },
          ],
        },
        'credits': <String, dynamic>{
          'cast': <dynamic>[
            <String, dynamic>{'name': 'Ator Teste'},
          ],
        },
      });
      final service = TmdbService(
        dio: Dio()..httpClientAdapter = adapter,
        apiKey: 'test_key',
        enableLogs: false,
      );

      final detalhes = await service.obterDetalhesFilme(42);

      expect(detalhes.trailerKey, 'xyz');
      expect(detalhes.elenco.single.name, 'Ator Teste');
      expect(adapter.lastOptions!.path, '/movie/42');
    });
  });
}
