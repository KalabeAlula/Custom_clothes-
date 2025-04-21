class SupabaseConfig {
  static const String url = 'https://ugalvkgvvczccdgvxbgp.supabase.co';
  static const String anonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVnYWx2a2d2dmN6Y2NkZ3Z4YmdwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDM0ODE4OTQsImV4cCI6MjA1OTA1Nzg5NH0.0hcJEgHUdf3y3QHUcLfpPzAYwQSQzmDDlhKW2P6RZY4';
}

class ChapaConfig {
  // Chapa secret key for production environment
  static const String secretKey =
      'CHASECK-YOUR-PRODUCTION-KEY'; // Replace with actual production key before deployment

  // Production callback URL
  static const String callbackUrl =
      'https://ugalvkgvvczccdgvxbgp.supabase.co/functions/v1/chapa-webhook';

  // Currency to use with Chapa (ETB - Ethiopian Birr is the default)
  static const String currency = 'ETB';

  // Mock response should be false in production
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
  // Production API URL - update this with your deployed server URL
  static const String apiUrl = 'https://custom-ware-email.onrender.com';

  // Endpoint for sending emails
  static const String sendEmailEndpoint = '/email/send';

  // Get the full URL for sending emails
  static String get sendEmailUrl => '$apiUrl$sendEmailEndpoint';
}
