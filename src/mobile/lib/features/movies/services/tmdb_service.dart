import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/config/env_config.dart';
import '../../../core/errors/app_exception.dart';
import '../models/genre.dart';
import '../models/movie.dart';
import '../models/movie_details.dart';

/// Cliente HTTP do catálogo de filmes (API REST do TMDB).
///
/// O [dio] pode ser injetado nos testes; em produção a chave de acesso vem
/// de [EnvConfig] (variável de ambiente de compilação), nunca do código-fonte.
class TmdbService {
  TmdbService({Dio? dio, String? apiKey, bool? enableLogs})
      : _dio = dio ?? Dio(_baseOptions()),
        _apiKey = apiKey ?? EnvConfig.tmdbApiKey {
    _dio.interceptors.addAll([
      InterceptorsWrapper(
        onRequest: (options, handler) {
          String key;
          try {
            key = _apiKey.isEmpty ? EnvConfig.requireTmdbApiKey() : _apiKey;
          } on AppException catch (e) {
            return handler.reject(
              DioException(requestOptions: options, error: e),
            );
          }
          options.queryParameters['api_key'] = key;
          options.queryParameters['language'] = 'pt-BR';
          return handler.next(options);
        },
      ),
      // Logs de rede apenas em debug para não expor requisições em produção.
      if (enableLogs ?? kDebugMode)
        LogInterceptor(
          requestHeader: false,
          responseBody: false,
          request: true,
        ),
    ]);
  }

  final Dio _dio;
  final String _apiKey;

  static BaseOptions _baseOptions() => BaseOptions(
        baseUrl: EnvConfig.tmdbBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: const <String, dynamic>{'Accept': 'application/json'},
      );

  /// Busca os filmes em cartaz e converte o JSON em modelos tipados.
  Future<List<Movie>> obterFilmesEmCartaz() async {
    try {
      final response = await _dio.get<dynamic>(
        '/movie/now_playing',
        queryParameters: const <String, dynamic>{'page': 1},
      );

      final data = response.data as Map<String, dynamic>? ?? <String, dynamic>{};
      final results = data['results'] as List<dynamic>? ?? <dynamic>[];

      return results.whereType<Map<String, dynamic>>().map(Movie.fromTmdb).toList();
    } on DioException catch (e) {
      if (e.error is AppException) throw e.error!;
      throw AppException(
        'Falha ao carregar filmes do servidor '
        '(${e.response?.statusCode ?? "sem resposta"}).',
      );
    } on AppException {
      rethrow;
    } catch (e) {
      throw const AppException('Erro de conexão ou timeout ao consultar filmes.');
    }
  }

  /// Lista de gêneros oficiais do TMDB, usada nos filtros da tela inicial.
  Future<List<Genre>> obterGeneros() async {
    try {
      final response = await _dio.get<dynamic>('/genre/movie/list');
      final data = response.data as Map<String, dynamic>? ?? <String, dynamic>{};
      final genres = data['genres'] as List<dynamic>? ?? <dynamic>[];
      return genres.whereType<Map<String, dynamic>>().map(Genre.fromTmdb).toList();
    } on DioException catch (e) {
      if (e.error is AppException) throw e.error!;
      throw const AppException('Falha ao carregar os gêneros.');
    } on AppException {
      rethrow;
    } catch (e) {
      throw const AppException('Erro de conexão ao consultar gêneros.');
    }
  }

  /// Detalhes complementares: trailer e elenco em uma única requisição.
  Future<MovieDetails> obterDetalhesFilme(int movieId) async {
    try {
      final response = await _dio.get<dynamic>(
        '/movie/$movieId',
        queryParameters: const <String, dynamic>{
          'append_to_response': 'credits,videos',
        },
      );
      final data = response.data as Map<String, dynamic>? ?? <String, dynamic>{};
      return MovieDetails.fromTmdb(data);
    } on DioException catch (e) {
      if (e.error is AppException) throw e.error!;
      throw const AppException('Falha ao carregar os detalhes do filme.');
    } on AppException {
      rethrow;
    } catch (e) {
      throw const AppException('Erro de conexão ao consultar detalhes.');
    }
  }
}
