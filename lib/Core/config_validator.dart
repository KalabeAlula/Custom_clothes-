import 'dart:developer' as developer;
import '../config.dart';

/// Result of configuration validation
class ConfigValidationResult {
  final bool isValid;
  final List<String> missingKeys;
  final List<String> warnings;
  final List<String> errors;

  const ConfigValidationResult({
    required this.isValid,
    required this.missingKeys,
    required this.warnings,
    required this.errors,
  });

  @override
  String toString() {
    return 'ConfigValidationResult(isValid: $isValid, missingKeys: $missingKeys, warnings: $warnings, errors: $errors)';
  }
}

/// Environment types for configuration
enum Environment { development, production, testing }

/// Configuration validator for Chapa payment integration
class ConfigValidator {
  static Environment _currentEnvironment = Environment.development;

  /// Get current environment
  static Environment get currentEnvironment => _currentEnvironment;

  /// Set current environment
  static void setEnvironment(Environment environment) {
    _currentEnvironment = environment;
    developer.log(
      'Environment set to: ${environment.name}',
      name: 'ConfigValidator',
    );
  }

  /// Validate all configuration on application startup
  static ConfigValidationResult validateStartupConfiguration() {
    developer.log('Starting configuration validation', name: 'ConfigValidator');

    final chapaResult = validateChapaCredentials();
    final supabaseResult = validateSupabaseCredentials();
    final emailResult = validateEmailCredentials();

    final allMissingKeys = <String>[];
    final allWarnings = <String>[];
    final allErrors = <String>[];

    // Combine results
    allMissingKeys.addAll(chapaResult.missingKeys);
    allMissingKeys.addAll(supabaseResult.missingKeys);
    allMissingKeys.addAll(emailResult.missingKeys);

    allWarnings.addAll(chapaResult.warnings);
    allWarnings.addAll(supabaseResult.warnings);
    allWarnings.addAll(emailResult.warnings);

    allErrors.addAll(chapaResult.errors);
    allErrors.addAll(supabaseResult.errors);
    allErrors.addAll(emailResult.errors);

    final isValid =
        chapaResult.isValid && supabaseResult.isValid && emailResult.isValid;

    final result = ConfigValidationResult(
      isValid: isValid,
      missingKeys: allMissingKeys,
      warnings: allWarnings,
      errors: allErrors,
    );

    if (!isValid) {
      developer.log(
        'Configuration validation failed: $result',
        name: 'ConfigValidator',
      );
    } else {
      developer.log('Configuration validation passed', name: 'ConfigValidator');
    }

    return result;
  }

  /// Validate Chapa payment credentials
  static ConfigValidationResult validateChapaCredentials() {
    final missingKeys = <String>[];
    final warnings = <String>[];
    final errors = <String>[];

    // Check secret key
    if (ChapaConfig.secretKey.isEmpty ||
        ChapaConfig.secretKey == 'CHASECK-YOUR-PRODUCTION-KEY') {
      missingKeys.add('ChapaConfig.secretKey');
      errors.add('Chapa secret key is not configured');
    }

    // Check callback URL
    if (ChapaConfig.callbackUrl.isEmpty) {
      missingKeys.add('ChapaConfig.callbackUrl');
      errors.add('Chapa callback URL is not configured');
    }

    // Environment-specific validation
    switch (_currentEnvironment) {
      case Environment.production:
        if (ChapaConfig.useMockResponse) {
          warnings.add('Mock responses are enabled in production environment');
        }
        if (ChapaConfig.secretKey.contains('TEST') ||
            ChapaConfig.secretKey.contains('SANDBOX')) {
          warnings.add('Using test/sandbox credentials in production');
        }
        break;
      case Environment.development:
        if (!ChapaConfig.useMockResponse &&
            ChapaConfig.secretKey == 'CHASECK-YOUR-PRODUCTION-KEY') {
          warnings.add(
            'Using placeholder credentials in development without mock mode',
          );
        }
        break;
      case Environment.testing:
        // Testing environment should use mock responses
        if (!ChapaConfig.useMockResponse) {
          warnings.add(
            'Mock responses should be enabled in testing environment',
          );
        }
        break;
    }

    final isValid = missingKeys.isEmpty && errors.isEmpty;

    return ConfigValidationResult(
      isValid: isValid,
      missingKeys: missingKeys,
      warnings: warnings,
      errors: errors,
    );
  }

  /// Validate Supabase credentials
  static ConfigValidationResult validateSupabaseCredentials() {
    final missingKeys = <String>[];
    final warnings = <String>[];
    final errors = <String>[];

    if (SupabaseConfig.url.isEmpty) {
      missingKeys.add('SupabaseConfig.url');
      errors.add('Supabase URL is not configured');
    }

    if (SupabaseConfig.anonKey.isEmpty) {
      missingKeys.add('SupabaseConfig.anonKey');
      errors.add('Supabase anonymous key is not configured');
    }

    final isValid = missingKeys.isEmpty && errors.isEmpty;

    return ConfigValidationResult(
      isValid: isValid,
      missingKeys: missingKeys,
      warnings: warnings,
      errors: errors,
    );
  }

  /// Validate email configuration
  static ConfigValidationResult validateEmailCredentials() {
    final missingKeys = <String>[];
    final warnings = <String>[];
    final errors = <String>[];

    if (EmailConfig.smtpUsername.isEmpty) {
      missingKeys.add('EmailConfig.smtpUsername');
      errors.add('SMTP username is not configured');
    }

    if (EmailConfig.smtpPassword.isEmpty) {
      missingKeys.add('EmailConfig.smtpPassword');
      errors.add('SMTP password is not configured');
    }

    if (EmailConfig.notificationEmail.isEmpty) {
      missingKeys.add('EmailConfig.notificationEmail');
      errors.add('Notification email is not configured');
    }

    final isValid = missingKeys.isEmpty && errors.isEmpty;

    return ConfigValidationResult(
      isValid: isValid,
      missingKeys: missingKeys,
      warnings: warnings,
      errors: errors,
    );
  }

  /// Check if payment operations should be allowed
  static bool shouldAllowPayments() {
    final chapaResult = validateChapaCredentials();

    // Allow payments if:
    // 1. Configuration is valid, OR
    // 2. We're in development/testing with mock responses enabled
    if (chapaResult.isValid) {
      return true;
    }

    if ((_currentEnvironment == Environment.development ||
            _currentEnvironment == Environment.testing) &&
        ChapaConfig.useMockResponse) {
      return true;
    }

    developer.log(
      'Payment operations blocked due to invalid configuration',
      name: 'ConfigValidator',
    );
    return false;
  }

  /// Log configuration errors for debugging
  static void logConfigurationErrors(ConfigValidationResult result) {
    if (!result.isValid) {
      developer.log('Configuration validation failed', name: 'ConfigValidator');

      for (final error in result.errors) {
        developer.log('ERROR: $error', name: 'ConfigValidator');
      }

      for (final missing in result.missingKeys) {
        developer.log('MISSING: $missing', name: 'ConfigValidator');
      }
    }

    for (final warning in result.warnings) {
      developer.log('WARNING: $warning', name: 'ConfigValidator');
    }
  }

  /// Get environment-specific configuration
  static Map<String, dynamic> getEnvironmentConfig() {
    switch (_currentEnvironment) {
      case Environment.development:
        return {
          'environment': 'development',
          'useMockResponse': true,
          'enableDetailedLogging': true,
          'chapaSecretKey': 'DEVELOPMENT_KEY',
        };
      case Environment.production:
        return {
          'environment': 'production',
          'useMockResponse': false,
          'enableDetailedLogging': false,
          'chapaSecretKey': ChapaConfig.secretKey,
        };
      case Environment.testing:
        return {
          'environment': 'testing',
          'useMockResponse': true,
          'enableDetailedLogging': true,
          'chapaSecretKey': 'TEST_KEY',
        };
    }
  }
}
