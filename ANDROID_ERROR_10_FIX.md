# Android Google Sign-In Error 10 (DEVELOPER_ERROR) Fix

## Error Message

```
PlatformException(sign_in_failed, com.google.android.gms.common.api.ApiException: 10: , null, null)
```

## What Error 10 Means

Error code **10** = **DEVELOPER_ERROR** - This means there's a configuration mismatch between your Android app and Google Cloud Console. The Google Play Services on your device cannot verify your app's identity.

## Your App Details

- **Package Name:** `com.example.custom_ware_clothes`
- **Debug SHA-1:** `36:B1:0E:CB:FC:43:27:25:44:B1:3E:C0:E4:B6:FF:87:39:47:1B:69`

## Step-by-Step Fix

### Step 1: Verify Google Cloud Console Configuration

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Navigate to **APIs & Services** > **Credentials**
3. You should see **THREE** OAuth 2.0 Client IDs:
   - ✅ **Web client** (for Supabase callback)
   - ✅ **Android client** (for your Android app)
   - ⚠️ **iOS client** (optional, only if you have iOS)

### Step 2: Check/Create Android OAuth Client

Click on your **Android client** (or create one if missing):

#### Required Configuration:

**Package name:**

```
com.example.custom_ware_clothes
```

**SHA-1 certificate fingerprint:**

```
36:B1:0E:CB:FC:43:27:25:44:B1:3E:C0:E4:B6:FF:87:39:47:1B:69
```

⚠️ **IMPORTANT:** The SHA-1 must match EXACTLY (including colons and case)

#### How to Add/Edit Android Client:

1. Click **Create Credentials** > **OAuth client ID**
2. Select **Android** as application type
3. Enter name: "Custom Ware Clothes - Android"
4. Enter package name: `com.example.custom_ware_clothes`
5. Enter SHA-1: `36:B1:0E:CB:FC:43:27:25:44:B1:3E:C0:E4:B6:FF:87:39:47:1B:69`
6. Click **Create**

### Step 3: Verify Web Client Configuration

Your Android app needs the **Web Client ID** to get the ID token. Make sure you have:

1. A **Web client** OAuth 2.0 Client ID
2. Copy the Web Client ID (looks like: `xxxxx-xxxxx.apps.googleusercontent.com`)
3. Add it to `lib/config.dart`:

```dart
class GoogleAuthConfig {
  static const String webClientId = 'YOUR_WEB_CLIENT_ID_HERE';
}
```

### Step 4: Enable Google Sign-In API

1. In Google Cloud Console, go to **APIs & Services** > **Library**
2. Search for "Google Sign-In API" or "Google+ API"
3. Click **Enable** if not already enabled

### Step 5: Wait for Propagation

⏱️ Google Cloud changes can take **5-10 minutes** to propagate. After making changes:

- Wait at least 5 minutes
- Try signing in again

### Step 6: Clean and Rebuild

```bash
flutter clean
flutter pub get
flutter build apk
flutter install
```

Or just run:

```bash
flutter run
```

## Common Mistakes

### ❌ Wrong Package Name

- Make sure it's exactly: `com.example.custom_ware_clothes`
- Check `android/app/build.gradle.kts` to verify

### ❌ Wrong SHA-1

- Must be the debug keystore SHA-1: `36:B1:0E:CB:FC:43:27:25:44:B1:3E:C0:E4:B6:FF:87:39:47:1B:69`
- Don't use SHA-256 (different fingerprint type)

### ❌ Missing Web Client ID

- Android needs the Web Client ID to get the ID token
- Add it to `lib/config.dart` as shown above

### ❌ Wrong Google Cloud Project

- Make sure all OAuth clients are in the SAME Google Cloud project
- Check the project name at the top of Google Cloud Console

### ❌ Not Waiting for Propagation

- Changes take 5-10 minutes to take effect
- Be patient!

## Verification Checklist

Before testing again, verify:

- [ ] Android OAuth client exists in Google Cloud Console
- [ ] Package name is `com.example.custom_ware_clothes`
- [ ] SHA-1 is `36:B1:0E:CB:FC:43:27:25:44:B1:3E:C0:E4:B6:FF:87:39:47:1B:69`
- [ ] Web OAuth client exists
- [ ] Web Client ID is added to `lib/config.dart`
- [ ] Google Sign-In API is enabled
- [ ] Waited 5-10 minutes after making changes
- [ ] Ran `flutter clean` and rebuilt the app

## Testing

After completing all steps:

1. Uninstall the old app from your device:

   ```bash
   adb uninstall com.example.custom_ware_clothes
   ```

2. Rebuild and install:

   ```bash
   flutter clean
   flutter run
   ```

3. Try Google Sign-In again

4. Check logs for success:
   ```bash
   adb logcat | grep -i "flutter\|google"
   ```

## Still Not Working?

### Check Package Name in build.gradle.kts

Open `android/app/build.gradle.kts` and verify:

```kotlin
android {
    namespace = "com.example.custom_ware_clothes"
    // ...
    defaultConfig {
        applicationId = "com.example.custom_ware_clothes"
        // ...
    }
}
```

### Verify SHA-1 Again

Run this command to double-check your SHA-1:

```bash
cd android
gradlew signingReport
```

Look for the SHA-1 under `Variant: debug` and make sure it matches what's in Google Cloud Console.

### Check Google Play Services

Make sure Google Play Services is up to date on your test device:

1. Open **Settings** > **Apps** > **Google Play Services**
2. Check version (should be recent)
3. Update if needed

### Enable Detailed Logging

Add this to see more details in your logs:

In `lib/Provider/User_Provider.dart`, find the `_signInWithGoogleMobile` method and add logging:

```dart
try {
  print('DEBUG: Starting Google Sign-In');
  print('DEBUG: Package name: com.example.custom_ware_clothes');
  print('DEBUG: Server Client ID: $serverClientId');

  final googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    serverClientId: serverClientId.isNotEmpty ? serverClientId : null,
  );

  print('DEBUG: GoogleSignIn instance created');
  final googleUser = await googleSignIn.signIn();
  print('DEBUG: Sign-in completed, user: ${googleUser?.email}');
  // ... rest of code
} catch (e) {
  print('DEBUG: Sign-in error: $e');
  // ... error handling
}
```

## Alternative: Use Firebase

If you continue having issues, consider using Firebase Authentication instead:

1. Add your app to Firebase Console
2. Firebase automatically handles the OAuth client configuration
3. Use `firebase_auth` package with Google Sign-In

## Additional Resources

- [Google Sign-In Error Codes](https://developers.google.com/android/reference/com/google/android/gms/common/api/CommonStatusCodes)
- [Flutter Google Sign-In Package](https://pub.dev/packages/google_sign_in)
- [Supabase Auth Documentation](https://supabase.com/docs/guides/auth/social-login/auth-google)

## Support

If you're still stuck after following all steps:

1. Double-check every configuration value
2. Try on a different Android device
3. Consider using Firebase as an alternative
4. Check if your Google Cloud project has any restrictions or quotas
