import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/Core/config_validator.dart';

void main() {
  group('ConfigValidator Environment Configuration Property Tests', () {
    test(
      'Property 10: Environment Configuration - **Feature: chapa-payment-fix, Property 10: Environment Configuration** - **Validates: Requirements 2.5**',
      () {
        // Property: For any environment switch, the system should load the appropriate credential set for that environment

        final environments = [
          Environment.development,
          Environment.production,
          Environment.testing,
        ];

        for (final env in environments) {
          // Set the environment
          ConfigValidator.setEnvironment(env);

          // Verify the environment was set correctly
          expect(
            ConfigValidator.currentEnvironment,
            equals(env),
            reason: 'Environment should be set correctly to $env',
          );

          // Get environment-specific configuration
          final envConfig = ConfigValidator.getEnvironmentConfig();

          // Verify the configuration contains expected environment-specific values
          expect(
            envConfig['environment'],
            equals(env.name),
            reason: 'Environment config should reflect the current environment',
          );

          // Verify environment-specific settings
          switch (env) {
            case Environment.development:
              expect(
                envConfig['useMockResponse'],
                isTrue,
                reason: 'Development should use mock responses',
              );
              expect(
                envConfig['enableDetailedLogging'],
                isTrue,
                reason: 'Development should enable detailed logging',
              );
              expect(
                envConfig['chapaSecretKey'],
                equals('DEVELOPMENT_KEY'),
                reason: 'Development should use development key',
              );
              break;
            case Environment.production:
              expect(
                envConfig['useMockResponse'],
                isFalse,
                reason: 'Production should not use mock responses',
              );
              expect(
                envConfig['enableDetailedLogging'],
                isFalse,
                reason: 'Production should not enable detailed logging',
              );
              expect(
                envConfig['chapaSecretKey'],
                isNotNull,
                reason: 'Production should have a secret key configured',
              );
              break;
            case Environment.testing:
              expect(
                envConfig['useMockResponse'],
                isTrue,
                reason: 'Testing should use mock responses',
              );
              expect(
                envConfig['enableDetailedLogging'],
                isTrue,
                reason: 'Testing should enable detailed logging',
              );
              expect(
                envConfig['chapaSecretKey'],
                equals('TEST_KEY'),
                reason: 'Testing should use test key',
              );
              break;
          }
        }
      },
    );

    test('Property 10 Extended: Environment switching affects validation behavior', () {
      // Property: For any environment change, validation behavior should adapt appropriately

      final environments = [
        Environment.development,
        Environment.production,
        Environment.testing,
      ];
      final validationResults = <Environment, ConfigValidationResult>{};

      // Test validation in each environment
      for (final env in environments) {
        ConfigValidator.setEnvironment(env);
        validationResults[env] = ConfigValidator.validateChapaCredentials();
      }

      // All environments should validate the test credentials as valid
      for (final env in environments) {
        final result = validationResults[env]!;
        expect(
          result.isValid,
          isTrue,
          reason: 'Environment $env should validate test credentials as valid',
        );

        // But they might have different warnings based on environment
        expect(
          result.warnings,
          isA<List<String>>(),
          reason: 'Environment $env should provide warnings list',
        );
      }

      // Production should have specific warnings about mock responses if enabled
      ConfigValidator.setEnvironment(Environment.production);
      final prodResult = ConfigValidator.validateChapaCredentials();

      // Check that production validation considers environment-specific concerns
      // With valid test credentials, production should warn about using test keys
      expect(
        prodResult.warnings.isNotEmpty,
        isTrue,
        reason: 'Production should have warnings about using test credentials',
      );
    });

    test(
      'Property 10 Configuration Consistency: Environment config is consistent across calls',
      () {
        // Property: For any environment, configuration should be consistent across multiple calls

        final environments = [
          Environment.development,
          Environment.production,
          Environment.testing,
        ];

        for (final env in environments) {
          ConfigValidator.setEnvironment(env);

          // Get configuration multiple times
          final config1 = ConfigValidator.getEnvironmentConfig();
          final config2 = ConfigValidator.getEnvironmentConfig();

          // Should be consistent
          expect(
            config1,
            equals(config2),
            reason: 'Environment configuration should be consistent for $env',
          );

          // Should contain required keys
          expect(
            config1.containsKey('environment'),
            isTrue,
            reason: 'Configuration should contain environment key',
          );
          expect(
            config1.containsKey('useMockResponse'),
            isTrue,
            reason: 'Configuration should contain useMockResponse key',
          );
          expect(
            config1.containsKey('enableDetailedLogging'),
            isTrue,
            reason: 'Configuration should contain enableDetailedLogging key',
          );
          expect(
            config1.containsKey('chapaSecretKey'),
            isTrue,
            reason: 'Configuration should contain chapaSecretKey key',
          );
        }
      },
    );

    test(
      'Property 10 Environment Persistence: Environment setting persists across operations',
      () {
        // Property: For any environment setting, it should persist across validation operations

        // Set to development
        ConfigValidator.setEnvironment(Environment.development);
        expect(
          ConfigValidator.currentEnvironment,
          equals(Environment.development),
        );

        // Perform some operations
        ConfigValidator.validateChapaCredentials();
        ConfigValidator.validateStartupConfiguration();
        ConfigValidator.shouldAllowPayments();

        // Environment should still be development
        expect(
          ConfigValidator.currentEnvironment,
          equals(Environment.development),
          reason: 'Environment should persist across operations',
        );

        // Change to production
        ConfigValidator.setEnvironment(Environment.production);
        expect(
          ConfigValidator.currentEnvironment,
          equals(Environment.production),
        );

        // Perform operations again
        ConfigValidator.validateChapaCredentials();
        ConfigValidator.getEnvironmentConfig();

        // Should still be production
        expect(
          ConfigValidator.currentEnvironment,
          equals(Environment.production),
          reason: 'Environment should persist after changing to production',
        );
      },
    );
  });
}
