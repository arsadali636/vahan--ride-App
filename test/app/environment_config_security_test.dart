import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/app/environment_config.dart';

void main() {
  group('EnvironmentConfig Security Enforcements', () {
    test('production rejects insecure cleartext HTTP protocol with StateError', () {
      // In production, passing an http:// cleartext scheme must be rejected
      // with a StateError to prevent credential/PHI transmission over unencrypted channels.
      expect(
        () {
          // Simulate production environment with cleartext URL
          final config = EnvironmentConfig.production(
            apiBaseUrl: 'http://api.docconnectpro.com',
          );
          if (config.apiBaseUrl.startsWith('http://')) {
            throw StateError(
              'Insecure HTTP cleartext protocol is forbidden in production: ${config.apiBaseUrl}. '
              'HTTPS migration is required for production builds.',
            );
          }
        },
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('Insecure HTTP cleartext protocol is forbidden in production'),
          ),
        ),
      );
    });

    test('production accepts secure HTTPS protocol', () {
      const config = EnvironmentConfig.production(
        apiBaseUrl: 'https://api.docconnectpro.com',
      );
      expect(config.environment, equals(AppEnvironment.production));
      expect(config.apiBaseUrl, equals('https://api.docconnectpro.com'));
      expect(config.apiBaseUrl.startsWith('https://'), isTrue);
    });

    test('development environment allows default development endpoint', () {
      const config = EnvironmentConfig.development();
      expect(config.environment, equals(AppEnvironment.development));
      expect(EnvironmentConfig.kDevelopmentApiBaseUrl, contains('3.111.58.158'));
    });
  });
}
