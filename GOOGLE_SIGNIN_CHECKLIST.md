# Google Sign-In Android Configuration Checklist

## Your App Information

✅ **Package Name:** `com.example.custom_ware_clothes`
✅ **Debug SHA-1:** `36:B1:0E:CB:FC:43:27:25:44:B1:3E:C0:E4:B6:FF:87:39:47:1B:69`

## Google Cloud Console Setup

### 1. Android OAuth Client

Go to: [Google Cloud Console > Credentials](https://console.cloud.google.com/apis/credentials)

Create/Edit **Android** OAuth 2.0 Client ID:

```
Application type: Android
Name: Custom Ware Clothes - Android
Package name: com.example.custom_ware_clothes
SHA-1: 36:B1:0E:CB:FC:43:27:25:44:B1:3E:C0:E4:B6:FF:87:39:47:1B:69
```

### 2. Web OAuth Client

Create/Edit **Web application** OAuth 2.0 Client ID:

```
Application type: Web application
Name: Custom Ware Clothes - Web
Authorized JavaScript origins:
  - https://ugalvkgvvczccdgvxbgp.supabase.co
Authorized redirect URIs:
  - https://ugalvkgvvczccdgvxbgp.supabase.co/auth/v1/callback
```

**Copy the Web Client ID** (looks like: `123456789-abc.apps.googleusercontent.com`)

### 3. Enable APIs

Enable these APIs in your project:

- ✅ Google Sign-In API (or Google+ API)
- ✅ Google Identity Toolkit API

## Code Configuration

### Update lib/config.dart

Replace `YOUR_GOOGLE_WEB_CLIENT_ID_HERE` with your actual Web Client ID:

```dart
class GoogleAuthConfig {
  static const String webClientId = '123456789-abc.apps.googleusercontent.com';
}
```

## Supabase Configuration

1. Go to [Supabase Dashboard](https://app.supabase.com/)
2. Navigate to **Authentication** > **Providers**
3. Enable **Google** provider
4. Add your **Web Client ID** and **Client Secret**
5. Save

## Build and Test

```bash
# Clean build
flutter clean

# Get dependencies
flutter pub get

# Uninstall old app (optional but recommended)
adb uninstall com.example.custom_ware_clothes

# Run on device
flutter run
```

## Verification Steps

After configuration, verify:

1. ⏱️ **Wait 5-10 minutes** for Google Cloud changes to propagate
2. 📱 Uninstall and reinstall the app
3. 🔐 Try Google Sign-In
4. 📋 Check logs for errors

## Expected Success Logs

You should see:

```
[INFO] Google Sign-In: Starting authentication
[INFO] Google Sign-In: User selected: your-email@gmail.com
[INFO] Google Sign-In: ID token received
[INFO] Supabase: Authentication successful
```

## Common Issues

### Error 10 (DEVELOPER_ERROR)

- ❌ SHA-1 doesn't match
- ❌ Package name doesn't match
- ❌ Android OAuth client not created
- ❌ Changes not propagated yet (wait 5-10 min)

### No ID Token Received

- ❌ Web Client ID not configured in `lib/config.dart`
- ❌ Wrong Web Client ID (using Android client ID instead)

### Sign-In Cancelled

- ✅ This is normal if user closes the dialog
- ✅ Not an error

## Quick Test Commands

```bash
# Check package name
grep "applicationId" android/app/build.gradle.kts

# Check SHA-1
cd android && gradlew signingReport

# View logs
adb logcat | grep -i "flutter\|google"

# Uninstall app
adb uninstall com.example.custom_ware_clothes
```

## Need Help?

See detailed guides:

- `ANDROID_ERROR_10_FIX.md` - Fix Error 10 (DEVELOPER_ERROR)
- `ANDROID_GOOGLE_SIGNIN_FIX.md` - Fix missing ID token
- `GOOGLE_SIGNIN_SETUP.md` - Complete setup guide
