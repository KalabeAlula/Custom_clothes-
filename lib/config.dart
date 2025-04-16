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
