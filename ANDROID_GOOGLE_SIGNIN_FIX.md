# Android Google Sign-In Fix

## Problem

Google Sign-In on Android was succeeding but not returning an ID token, causing authentication to fail with the error:

```
[GOOGLE_MOBILE_NO_ID_TOKEN] Google Sign-In succeeded but no ID token was returned.
Make sure serverClientId (Web Client ID) is configured correctly.
Context: {has_access_token: true, user_email: xxx, server_client_id_set: false}
```

## Root Cause

The `serverClientId` (Web Client ID) was not being passed to the `GoogleSignIn` instance on Android. The code was trying to get it from `String.fromEnvironment`, which only works at compile time with `--dart-define` flags.

## Solution

The fix involves two steps:

### 1. Add Web Client ID to config.dart

A new `GoogleAuthConfig` class has been added to `lib/config.dart`:

```dart
class GoogleAuthConfig {
  // OAuth 2.0 Web Client ID from Google Cloud Console
  // This is required for Android/iOS to get the ID token for Supabase authentication
  // Get this from: Google Cloud Console > APIs & Services > Credentials > OAuth 2.0 Client IDs > Web client
  static const String webClientId = 'YOUR_GOOGLE_WEB_CLIENT_ID_HERE';
}
```

### 2. Update User_Provider.dart

The `_signInWithGoogleMobile` method now uses the config value instead of `String.fromEnvironment`:

```dart
// Get Web Client ID from config
const serverClientId = GoogleAuthConfig.webClientId;

// Create GoogleSignIn instance with v6.x API
final googleSignIn = GoogleSignIn(
  scopes: ['email', 'profile'],
  serverClientId: serverClientId.isNotEmpty ? serverClientId : null,
);
```

## How to Get Your Web Client ID

### Step 1: Go to Google Cloud Console

1. Visit [Google Cloud Console](https://console.cloud.google.com/)
2. Select your project (or create one if you haven't)

### Step 2: Navigate to Credentials

1. Go to **APIs & Services** > **Credentials**
2. Look for your OAuth 2.0 Client IDs

### Step 3: Find the Web Client ID

You should see multiple OAuth 2.0 Client IDs:

- **Web client** (auto created by Google Service)
- **Android client** (for your Android app)
- **iOS client** (if you have iOS configured)

**Important:** You need the **Web client** ID, NOT the Android client ID!

The Web Client ID looks like:

```
123456789012-abcdefghijklmnopqrstuvwxyz123456.apps.googleusercontent.com
```

### Step 4: Copy and Configure

1. Click on the **Web client** to view details
2. Copy the **Client ID** (the long string ending in `.apps.googleusercontent.com`)
3. Open `lib/config.dart` in your project
4. Replace `'YOUR_GOOGLE_WEB_CLIENT_ID_HERE'` with your actual Web Client ID:

```dart
class GoogleAuthConfig {
  static const String webClientId = '123456789012-abcdefghijklmnopqrstuvwxyz123456.apps.googleusercontent.com';
}
```

## Verify Your Setup

### Required Google Cloud Console Configuration

Make sure you have all three OAuth clients configured:

#### 1. Web Client

- **Authorized JavaScript origins:**
  ```
  https://ugalvkgvvczccdgvxbgp.supabase.co
  ```
- **Authorized redirect URIs:**
  ```
  https://ugalvkgvvczccdgvxbgp.supabase.co/auth/v1/callback
  ```

#### 2. Android Client

- **Package name:** `com.example.custom_ware_clothes`
- **SHA-1 certificate fingerprint:** Your debug/release SHA-1 (see below)

#### 3. iOS Client (if applicable)

- **Bundle ID:** Your iOS bundle identifier

### Get Your Android SHA-1 Fingerprint

If you haven't added your SHA-1 fingerprint yet:

**For Debug Build:**

```bash
cd android
gradlew signingReport
```

Look for the SHA-1 under `Variant: debug` > `Config: debug`

**For Release Build:**
You'll need the SHA-1 from your release keystore.

### Add SHA-1 to Google Cloud Console

1. Go to **APIs & Services** > **Credentials**
2. Click on your **Android client**
3. Add your SHA-1 fingerprint
4. Save

## Testing

After configuring the Web Client ID:

1. Rebuild your Android app:

   ```bash
   flutter clean
   flutter pub get
   flutter build apk
   ```

2. Install and run on your Android device:

   ```bash
   flutter run
   ```

3. Try signing in with Google
4. Check the logs - you should see:
   ```
   server_client_id_set: true
   ```

## Troubleshooting

### Still getting "server_client_id_set: false"?

- Make sure you saved `lib/config.dart` after adding the Web Client ID
- Run `flutter clean` and rebuild
- Verify you're using the **Web** Client ID, not the Android Client ID

### "Sign-in failed" or "Invalid client"?

- Verify your SHA-1 fingerprint is added to the Android OAuth client
- Make sure your package name matches: `com.example.custom_ware_clothes`
- Wait 5-10 minutes for Google Cloud changes to propagate

### "No ID token received" still appearing?

- Double-check the Web Client ID is correct (should end in `.apps.googleusercontent.com`)
- Verify the Web Client ID is from the same Google Cloud project as your Android client
- Check that Supabase has the same Web Client ID configured in Authentication > Providers > Google

## Security Note

**Important:** The Web Client ID is not a secret and can be safely committed to version control. However, never commit:

- Client Secret (used by Supabase, not in your Flutter code)
- API keys with write permissions
- Private keys or keystores

## Additional Resources

- [Google Sign-In for Flutter](https://pub.dev/packages/google_sign_in)
- [Supabase Auth with Google](https://supabase.com/docs/guides/auth/social-login/auth-google)
- [Google Cloud Console](https://console.cloud.google.com/)
