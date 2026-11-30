import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/env_config.dart';
import 'package:mobile/core/errors/app_exception.dart';

void main() {
  group('EnvConfig', () {
    test('uses HTTPS endpoints only', () {
      expect(EnvConfig.tmdbBaseUrl, 'https://api.themoviedb.org/3');
      expect(EnvConfig.tmdbImageBaseUrl, startsWith('https://'));
    });

    test('exposes the key state without hardcoding its value', () {
      expect(EnvConfig.hasTmdbApiKey, EnvConfig.tmdbApiKey.isNotEmpty);
    });

    test('fails clearly when the API key was not provided', () {
      if (EnvConfig.hasTmdbApiKey) {
        expect(EnvConfig.requireTmdbApiKey(), EnvConfig.tmdbApiKey);
      } else {
        expect(
          EnvConfig.requireTmdbApiKey,
          throwsA(isA<AppException>()),
        );
      }
    });
  });
}
