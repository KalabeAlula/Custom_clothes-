class SupabaseConfig {
  static const String url = 'https://ugalvkgvvczccdgvxbgp.supabase.co';
  static const String anonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVnYWx2a2d2dmN6Y2NkZ3Z4YmdwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDM0ODE4OTQsImV4cCI6MjA1OTA1Nzg5NH0.0hcJEgHUdf3y3QHUcLfpPzAYwQSQzmDDlhKW2P6RZY4';
}

class ChapaConfig {
  static const String secretKey =
      'CHASECK_TEST-Ouxu9VCewfATUrpaM3wK45RkMISCVjX8';
  static const String callbackUrl =
      'https://ugalvkgvvczccdgvxbgp.supabase.co/functions/v1/chapa-webhook';
  static const String currency = 'ETB';
  static const bool useMockResponse = false;
}

class EmailConfig {
  static const String smtpHostname = 'smtp.gmail.com';
  static const int smtpPort = 587;
  static const String smtpUsername = 'kaleab2.0alu@gmail.com';
  static const String smtpPassword = 'oepd qywd asjc cvap';
  static const String notificationEmail = 'kaleab2.0alu@gmail.com';
}

class NodemailerConfig {
  // Use local server for development, production server for deployment
  static const String _localApiUrl = 'http://localhost:3000';
  static const String _prodApiUrl = 'https://customwearbackend.vercel.app';

  // Switch between local and production based on environment
  // Set to false for production deployment, true for local development
  static const bool _useLocalServer = false;

  static String get apiUrl => _useLocalServer ? _localApiUrl : _prodApiUrl;

  static const String sendEmailEndpoint = 'send-email';
  static String get sendEmailUrl => '$apiUrl/$sendEmailEndpoint';

  // Chapa proxy endpoints
  static String get chapaInitializeUrl => '$apiUrl/chapa/initialize';
  static String get chapaVerifyUrl => '$apiUrl/chapa/verify';

  // Health check endpoint for connection testing
  static String get healthCheckUrl => '$apiUrl/health';
  static String get statusUrl => '$apiUrl/api/status';
}

class GoogleAuthConfig {
  // OAuth 2.0 Web Client ID from Google Cloud Console
  // This is required for Android/iOS to get the ID token for Supabase authentication
  // Get this from: Google Cloud Console > APIs & Services > Credentials > OAuth 2.0 Client IDs > Web client
  static const String webClientId =
      '1077377125347-ng126mr3e3sio8qrae23buukcf2qgm8e.apps.googleusercontent.com';
}

class TelebirrConfig {
  static const String appKey = 'YOUR_TELEBIRR_APP_KEY';
  static const String appId = 'YOUR_TELEBIRR_APP_ID';
  static const String merchantId = 'YOUR_TELEBIRR_MERCHANT_ID';
  static const String baseUrl = 'https://api.telebirr.com/api/v1';
  static const String notifyUrl =
      'https://ugalvkgvvczccdgvxbgp.supabase.co/functions/v1/telebirr-webhook';
  static const String returnUrl =
      'https://customwareclothes.com/payment/return';
  static const String currency = 'ETB';
  static const String timeoutExpress = '30';
  static const bool useMockResponse = false;
  static const bool enableDetailedLogging = true;
}
