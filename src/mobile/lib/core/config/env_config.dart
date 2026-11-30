import '../errors/app_exception.dart';

/// Configuração de ambiente e credenciais da aplicação.
///
/// A chave da API do TMDB **não** é gravada no código-fonte. Ela é injetada
/// em tempo de compilação através de:
///
/// ```sh
/// flutter run --dart-define=TMDB_API_KEY=SUA_CHAVE
/// ```
///
/// Assim o repositório permanece livre de segredos e a mesma build pode ser
/// gerada para desenvolvimento, teste e produção com chaves diferentes.
class EnvConfig {
  const EnvConfig._();

  /// Chave lida do ambiente compilado. Vazia quando não foi informada.
  static const String tmdbApiKey = String.fromEnvironment('TMDB_API_KEY');

  /// Base URL da API REST (sempre HTTPS).
  static const String tmdbBaseUrl = 'https://api.themoviedb.org/3';

  /// Base URL das imagens (sempre HTTPS).
  static const String tmdbImageBaseUrl = 'https://image.tmdb.org/t/p';

  static bool get hasTmdbApiKey => tmdbApiKey.isNotEmpty;

  /// Retorna a chave configurada ou lança um erro claro quando ela falta.
  static String requireTmdbApiKey() {
    if (!hasTmdbApiKey) {
      throw const AppException(
        'TMDB_API_KEY não configurada. Informe --dart-define=TMDB_API_KEY=SUA_CHAVE.',
      );
    }
    return tmdbApiKey;
  }
}
