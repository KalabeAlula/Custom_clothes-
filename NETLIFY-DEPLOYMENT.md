# Netlify Deployment Guide for Custom Ware Clothes

This document contains essential information for deploying your Flutter web application to Netlify.

## Deployment Script

A batch script `deploy-to-netlify.bat` has been created to automate the deployment process. You can simply run this script in Windows to:

1. Build your Flutter web app with proper CSP (Content Security Policy) support
2. Configure the environment variables for Supabase and Chapa
3. Deploy to Netlify

## Manual Deployment Steps

If you need to manually deploy or want to understand the process:

### 1. Build Flutter Web App

Always build your Flutter web app with the `--csp` flag to ensure Content Security Policy compliance:

```bash
flutter clean
flutter build web --release --csp
```

### 2. Add Essential Configuration Files

#### Environment Variables in index.html

Make sure your `index.html` file contains these environment variables before the `</head>` tag:

```html
<!-- Environment variables for Supabase and Chapa -->
<script>
  window.SUPABASE_URL = "https://ugalvkgvvczccdgvxbgp.supabase.co";
  window.SUPABASE_ANON_KEY =
    "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVnYWx2a2d2dmN6Y2NkZ3Z4YmdwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDM0ODE4OTQsImV4cCI6MjA1OTA1Nzg5NH0.0hcJEgHUdf3y3QHUcLfpPzAYwQSQzmDDlhKW2P6RZY4";

  // Chapa payment gateway configuration
  window.CHAPA_SECRET_KEY = "CHASECK_TEST-eliEWDDUNUEQ0ChwEl6zfzcyscMhlc7S";
  window.CHAPA_CALLBACK_URL =
    "https://customized-wearable-clothes.netlify.app/payment/callback";
  window.CHAPA_CURRENCY = "ETB";
</script>
<script src="environment.js" defer></script>
```

#### Create environment.js

Create the `environment.js` file in the `build/web` directory:

```javascript
// Make sure environment variables are accessible
window.addEventListener("flutterInAppWebViewPlatformReady", function (event) {
  // Trigger a custom event to notify Flutter that environment vars are ready
  window.dispatchEvent(
    new CustomEvent("environmentVarsReady", {
      detail: {
        supabaseUrl: window.SUPABASE_URL,
        supabaseAnonKey: window.SUPABASE_ANON_KEY,
        chapaSecretKey: window.CHAPA_SECRET_KEY,
        chapaCallbackUrl: window.CHAPA_CALLBACK_URL,
        chapaCurrency: window.CHAPA_CURRENCY,
      },
    })
  );
});
```

#### Create \_env file

Create an `_env` file in the `build/web` directory with these variables:

```
SUPABASE_URL=https://ugalvkgvvczccdgvxbgp.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVnYWx2a2d2dmN6Y2NkZ3Z4YmdwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDM0ODE4OTQsImV4cCI6MjA1OTA1Nzg5NH0.0hcJEgHUdf3y3QHUcLfpPzAYwQSQzmDDlhKW2P6RZY4
CHAPA_SECRET_KEY=CHASECK_TEST-eliEWDDUNUEQ0ChwEl6zfzcyscMhlc7S
CHAPA_CALLBACK_URL=https://customized-wearable-clothes.netlify.app/payment/callback
CHAPA_CURRENCY=ETB
```

### 3. Deploy to Netlify

Deploy the web app to Netlify:

```bash
netlify deploy --dir=build/web --prod
```

## Content Security Policy (CSP)

The Content Security Policy in your `netlify.toml` file is crucial for proper functionality. It allows:

- Supabase connections
- Chapa API connections
- Google Fonts
- CanvasKit resources from Google CDN

Your current CSP configuration:

```toml
Content-Security-Policy = "default-src 'self'; connect-src 'self' https://ugalvkgvvczccdgvxbgp.supabase.co wss://*.supabase.co https://api.chapa.co https://www.gstatic.com https://*.gstatic.com https://fonts.googleapis.com https://fonts.gstatic.com; script-src 'self' 'unsafe-inline' 'unsafe-eval' https://www.gstatic.com https://*.gstatic.com; style-src 'self' 'unsafe-inline' https://fonts.googleapis.com; img-src 'self' data: https:; font-src 'self' data: https://fonts.gstatic.com; frame-src 'self' https://checkout.chapa.co;"
```

## Troubleshooting

If you encounter a white screen:

1. Check browser console for CSP errors
2. Verify that your Flutter web app was built with the `--csp` flag
3. Make sure your `netlify.toml` has the correct CSP configuration
4. Ensure all environment variables are properly configured in the index.html

## Website Information

- **Website URL:** https://customized-wearable-clothes.netlify.app
- **Netlify Admin:** https://app.netlify.com/sites/customized-wearable-clothes
