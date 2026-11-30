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
      );

      expect(
        service.obterFilmesEmCartaz(),
        throwsA(isA<AppException>()),
      );
    });
  });
}
