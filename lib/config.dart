class SupabaseConfig {
  static const String url = 'https://ugalvkgvvczccdgvxbgp.supabase.co';
  static const String anonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVnYWx2a2d2dmN6Y2NkZ3Z4YmdwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDM0ODE4OTQsImV4cCI6MjA1OTA1Nzg5NH0.0hcJEgHUdf3y3QHUcLfpPzAYwQSQzmDDlhKW2P6RZY4';
}

class ChapaConfig {
  // Replace with your actual Chapa secret key from your Chapa dashboard
  static const String secretKey =
      'CHASECK_TEST-eliEWDDUNUEQ0ChwEl6zfzcyscMhlc7S';

  // Callback URL for Chapa to redirect to after payment
  // This should point to your actual callback URL in production
  static const String callbackUrl =
      'https://webhook.site/your-unique-webhook-id';

  // Currency to use with Chapa (ETB - Ethiopian Birr is the default)
  static const String currency = 'ETB';

  // Use mock response instead of real API calls for testing
  // Set to true to bypass actual API calls during development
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
  // IMPORTANT: Choose one of these options based on your environment

  // DEVELOPMENT OPTIONS
  // Option 1: For local testing on Android Emulator
  // static const String apiUrl = 'http://10.0.2.2:3000';

  // Option 2: For physical devices on same WiFi
  // Using EmailJS API base URL without any endpoints - we'll handle endpoints separately
  static const String apiUrl = 'https://api.emailjs.com/api/v1.0';

  // BACKUP OPTION: Using localhost for development if running Node.js server locally
  // Uncomment this line if you're running the server on this machine
  // static const String apiUrl = 'http://localhost:3000';

  // PRODUCTION OPTIONS
  // Uncomment and update the URL when deploying to production
  // static const String apiUrl = 'https://your-deployed-server-url.com';
  // Examples:
  // static const String apiUrl = 'https://custom-ware-email.onrender.com';
  // static const String apiUrl = 'https://custom-ware-email.herokuapp.com';
  // static const String apiUrl = 'https://custom-ware-email.up.railway.app';

  // Endpoint for sending emails
  static const String sendEmailEndpoint = '/email/send';

  // Get the full URL for sending emails
  static String get sendEmailUrl => '$apiUrl$sendEmailEndpoint';
}
