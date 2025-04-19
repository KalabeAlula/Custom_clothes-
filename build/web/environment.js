// Make sure environment variables are accessible
window.addEventListener('flutterInAppWebViewPlatformReady', function(event) {
  // Trigger a custom event to notify Flutter that environment vars are ready
  window.dispatchEvent(new CustomEvent('environmentVarsReady', {
    detail: {
      supabaseUrl: window.SUPABASE_URL,
      supabaseAnonKey: window.SUPABASE_ANON_KEY,
      chapaSecretKey: window.CHAPA_SECRET_KEY,
      chapaCallbackUrl: window.CHAPA_CALLBACK_URL,
      chapaCurrency: window.CHAPA_CURRENCY
    }
  }));
}); 