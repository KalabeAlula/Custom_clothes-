# Quick Fix Steps for Android Google Sign-In

## What Was Fixed

✅ Added `GoogleAuthConfig` class to `lib/config.dart`
✅ Updated `lib/Provider/User_Provider.dart` to use the config
✅ Added import for config in User_Provider.dart

## What You Need to Do Now

### Step 1: Get Your Web Client ID

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Navigate to **APIs & Services** > **Credentials**
3. Find your **Web client** (NOT Android client)
4. Copy the Client ID (looks like: `xxxxx.apps.googleusercontent.com`)

### Step 2: Update config.dart

Open `lib/config.dart` and replace this line:

```dart
static const String webClientId = 'YOUR_GOOGLE_WEB_CLIENT_ID_HERE';
```

With your actual Web Client ID:

```dart
static const String webClientId = '123456789012-abcdefg.apps.googleusercontent.com';
```

### Step 3: Rebuild and Test

```bash
flutter clean
flutter pub get
flutter run
```

## That's It!

Your Android Google Sign-In should now work correctly and return the ID token.

For detailed troubleshooting, see `ANDROID_GOOGLE_SIGNIN_FIX.md`.
