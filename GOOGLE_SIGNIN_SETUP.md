# Google Sign-In Setup Guide

This guide explains how to configure Google Sign-In for the Custom Ware Clothes application.

## Prerequisites

- Supabase project (already configured)
- Google Cloud Console account
- Flutter application with Supabase integration

## Step 1: Configure Google Cloud Console

### 1.1 Create OAuth 2.0 Credentials

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your project or create a new one
3. Navigate to **APIs & Services** > **Credentials**
4. Click **Create Credentials** > **OAuth client ID**
5. If prompted, configure the OAuth consent screen first:
   - Choose **External** user type
   - Fill in application name: "Custom Ware Clothes"
   - Add your email as support email
   - Add authorized domains (your Supabase project domain)
   - Save and continue

### 1.2 Create Web Application Credentials

1. Select **Web application** as the application type
2. Name it "Custom Ware Clothes - Web"
3. Add **Authorized JavaScript origins**:
   ```
   https://ugalvkgvvczccdgvxbgp.supabase.co
   ```
4. Add **Authorized redirect URIs**:
   ```
   https://ugalvkgvvczccdgvxbgp.supabase.co/auth/v1/callback
   ```
5. Click **Create**
6. Copy the **Client ID** and **Client Secret** (you'll need these for Supabase)

### 1.3 Enable Google+ API (if required)

1. Navigate to **APIs & Services** > **Library**
2. Search for "Google+ API"
3. Click **Enable**

## Step 2: Configure Supabase

### 2.1 Enable Google Provider

1. Go to your [Supabase Dashboard](https://app.supabase.com/)
2. Select your project: `ugalvkgvvczccdgvxbgp`
3. Navigate to **Authentication** > **Providers**
4. Find **Google** in the list
5. Toggle **Enable Sign in with Google**

### 2.2 Add Google Credentials

1. Paste your **Client ID** from Google Cloud Console
2. Paste your **Client Secret** from Google Cloud Console
3. Click **Save**

### 2.3 Configure Redirect URLs (if needed)

Supabase automatically configures the redirect URL, but verify it matches:

```
https://ugalvkgvvczccdgvxbgp.supabase.co/auth/v1/callback
```

## Step 3: Test the Integration

### 3.1 Run the Application

```bash
flutter run -d chrome
```

### 3.2 Test Sign Up with Google

1. Navigate to the registration page (`/register`)
2. Click **Sign up with Google**
3. Complete the Google OAuth flow
4. Verify you're redirected back to the home page
5. Check that your user profile was created in Supabase

### 3.3 Test Sign In with Google

1. Log out from the application
2. Navigate to the login page (`/login`)
3. Click **Sign in with Google**
4. Complete the Google OAuth flow
5. Verify you're redirected back to the home page
6. Check that your last login timestamp was updated

## Step 4: Production Deployment

### 4.1 Update Google Cloud Console for Production

When deploying to production, add your production URLs:

**Authorized JavaScript origins:**

```
https://your-production-domain.com
```

**Authorized redirect URIs:**

```
https://ugalvkgvvczccdgvxbgp.supabase.co/auth/v1/callback
```

### 4.2 Update OAuth Consent Screen

1. Add your production domain to authorized domains
2. Consider switching to **Internal** user type if applicable
3. Add privacy policy and terms of service URLs

## Troubleshooting

### Issue: OAuth Flow Freezes After Entering Email

**Symptoms:** Google sign-in freezes or hangs after entering email address

**Root Cause:** Usually redirect URI configuration mismatch

**Solution:**

1. **Check Google Cloud Console Configuration:**

   - Go to [Google Cloud Console](https://console.cloud.google.com/)
   - Navigate to **APIs & Services** > **Credentials**
   - Edit your OAuth 2.0 Client ID
   - Ensure **Authorized JavaScript origins** includes:
     ```
     http://localhost:3000
     https://ugalvkgvvczccdgvxbgp.supabase.co
     ```
   - Ensure **Authorized redirect URIs** includes ONLY:
     ```
     https://ugalvkgvvczccdgvxbgp.supabase.co/auth/v1/callback
     ```
   - **Remove any localhost redirect URIs** (common mistake)

2. **Check OAuth Consent Screen:**

   - Navigate to **OAuth consent screen**
   - Ensure your email is added as a **Test user** (for External apps)
   - Verify **Authorized domains** includes: `ugalvkgvvczccdgvxbgp.supabase.co`

3. **Clear Browser Cache:**

   ```bash
   # Clear browser cache and cookies for localhost:3000
   # Or try in incognito/private mode
   ```

4. **Wait for Propagation:**
   - Google changes can take 5-10 minutes to propagate
   - Try again after waiting

### Issue: "redirect_uri_mismatch" Error

**Solution:** Ensure the redirect URI in Google Cloud Console exactly matches:

```
https://ugalvkgvvczccdgvxbgp.supabase.co/auth/v1/callback
```

### Issue: "Access blocked: This app's request is invalid"

**Solution:**

1. Verify OAuth consent screen is properly configured
2. Ensure your email is added as a test user (for External apps in testing mode)
3. Check that all required scopes are configured

### Issue: User profile not created after Google sign-in

**Solution:**

1. Check Supabase logs for errors
2. Verify the `users` table exists and has proper permissions
3. Check that the `authStateProvider` is properly handling the OAuth callback

### Issue: "Failed to initiate Google sign-in"

**Solution:**

1. Verify Google provider is enabled in Supabase
2. Check that Client ID and Client Secret are correctly configured
3. Ensure your application is running on a supported platform (web, mobile)

### Issue: Google Sign-In button not appearing

**Solution:**

1. Verify the `GoogleAuthButton` widget is imported correctly
2. Check that there are no build errors in the console
3. Ensure the widget is properly added to the login/signup pages

### Debug Mode: Enable Detailed Logging

Add this to your `GoogleAuthNotifier.signInWithGoogle()` method for debugging:

```dart
Future<bool> signInWithGoogle() async {
  state = state.copyWith(isLoading: true, clearError: true);

  try {
    print('DEBUG: Starting Google OAuth flow');
    final supabase = Supabase.instance.client;

    print('DEBUG: Supabase URL: ${supabase.supabaseUrl}');
    print('DEBUG: Current user: ${supabase.auth.currentUser?.email}');

    // Initiate Google OAuth flow
    final response = await supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: null,
    );

    print('DEBUG: OAuth response: $response');

    if (!response) {
      print('DEBUG: OAuth initiation failed');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to initiate Google sign-in. Please try again.',
      );
      return false;
    }

    print('DEBUG: OAuth flow initiated successfully');
    state = state.copyWith(isLoading: false);
    return true;
  } catch (e, stackTrace) {
    print('DEBUG: OAuth error: $e');
    print('DEBUG: Stack trace: $stackTrace');
    // ... rest of error handling
  }
}
```

## Security Considerations

### 1. Client Secret Protection

- Never commit the Client Secret to version control
- Store it securely in Supabase (it's already handled by Supabase)
- Rotate credentials periodically

### 2. Scope Limitations

The application requests only necessary scopes:

- `email`: User's email address
- `profile`: User's basic profile information (name, picture)

### 3. HTTPS Requirement

- OAuth callbacks must use HTTPS in production
- Local development can use HTTP (localhost)

### 4. Token Storage

- Supabase handles secure token storage
- Tokens are automatically refreshed
- Sessions expire based on Supabase configuration

## User Data Handling

### Data Collected from Google

When a user signs in with Google, the following data is collected:

- **Email**: Used as the primary identifier
- **Full Name**: Extracted from Google profile
- **Profile Picture**: Available but not currently stored

### Default Values for Google Users

Google users have the following default values:

- **Phone**: Empty string (can be updated later)
- **Address**: Empty string (can be updated later)
- **Role**: "customer"
- **Email Verified**: Automatically set to true

### Profile Completion

Consider prompting Google users to complete their profile (phone, address) after first sign-in for a better experience.

## Additional Resources

- [Supabase Auth Documentation](https://supabase.com/docs/guides/auth)
- [Google OAuth 2.0 Documentation](https://developers.google.com/identity/protocols/oauth2)
- [Flutter Supabase Package](https://pub.dev/packages/supabase_flutter)

## Support

If you encounter issues not covered in this guide:

1. Check Supabase logs in the dashboard
2. Review browser console for errors
3. Verify all configuration steps were completed
4. Contact support with specific error messages
