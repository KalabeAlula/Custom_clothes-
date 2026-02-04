// Example configuration file
// Copy this to config.dart and fill in your actual values
// NEVER commit config.dart to version control

class SupabaseConfig {
  static const String url = 'YOUR_SUPABASE_URL';
  static const String anonKey = 'YOUR_SUPABASE_ANON_KEY';
}

class ChapaConfig {
  static const String secretKey = 'YOUR_CHAPA_SECRET_KEY';
  static const String callbackUrl = 'YOUR_CALLBACK_URL';
  static const String currency = 'ETB';
  static const bool useMockResponse = false;
}

class EmailConfig {
  static const String smtpHostname = 'smtp.gmail.com';
  static const int smtpPort = 587;
  static const String smtpUsername = 'YOUR_EMAIL@gmail.com';
  static const String smtpPassword = 'YOUR_APP_PASSWORD';
  static const String notificationEmail = 'YOUR_EMAIL@gmail.com';
}

class NodemailerConfig {
  static const String _localApiUrl = 'http://localhost:3000';
  static const String _prodApiUrl = 'YOUR_PRODUCTION_API_URL';
  static const bool _useLocalServer = false;

  static String get apiUrl => _useLocalServer ? _localApiUrl : _prodApiUrl;
  static const String sendEmailEndpoint = 'send-email';
  static String get sendEmailUrl => '$apiUrl/$sendEmailEndpoint';
  static String get chapaInitializeUrl => '$apiUrl/chapa/initialize';
  static String get chapaVerifyUrl => '$apiUrl/chapa/verify';
  static String get healthCheckUrl => '$apiUrl/health';
  static String get statusUrl => '$apiUrl/api/status';
}

class GoogleAuthConfig {
  static const String webClientId = 'YOUR_GOOGLE_WEB_CLIENT_ID';
}

class TelebirrConfig {
  static const String appKey = 'YOUR_TELEBIRR_APP_KEY';
  static const String appId = 'YOUR_TELEBIRR_APP_ID';
  static const String merchantId = 'YOUR_TELEBIRR_MERCHANT_ID';
  static const String baseUrl = 'https://api.telebirr.com/api/v1';
  static const String notifyUrl = 'YOUR_NOTIFY_URL';
  static const String returnUrl = 'YOUR_RETURN_URL';
  static const String currency = 'ETB';
  static const String timeoutExpress = '30';
  static const bool useMockResponse = false;
  static const bool enableDetailedLogging = true;
}
