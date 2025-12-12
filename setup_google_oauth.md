# Google OAuth Setup Instructions

## Quick Fix Steps

### 1. Supabase Dashboard Configuration

1. Go to your [Supabase Dashboard](https://supabase.com/dashboard)
2. Select your project: `ugalvkgvvczccdgvxbgp`
3. Navigate to **Authentication** → **URL Configuration**
4. Set the following:

**Site URL:**

```
http://localhost:3000
```

**Redirect URLs:** (Add all of these)

```
http://localhost:3000
http://localhost:3000/
http://localhost:3000/#/
https://ugalvkgvvczccdgvxbgp.supabase.co/auth/v1/callback
```

### 2. Google Cloud Console Configuration

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Navigate to **APIs & Services** → **Credentials**
3. Find your OAuth 2.0 Client ID and click **Edit**
4. In **Authorized redirect URIs**, add:

```
https://ugalvkgvvczccdgvxbgp.supabase.co/auth/v1/callback
http://localhost:3000
http://localhost:3000/
```

### 3. Enable Google OAuth in Supabase

1. In Supabase Dashboard → **Authentication** → **Providers**
2. Find **Google** and click **Enable**
3. Enter your Google OAuth credentials:
   - **Client ID**: From Google Cloud Console
   - **Client Secret**: From Google Cloud Console

### 4. Test the Fix

1. **Clear browser cache** completely (Ctrl+Shift+Delete)
2. **Restart your Flutter app**:
   ```bash
   flutter run -d chrome --web-port=3000
   ```
3. Try Google sign-in again

## Troubleshooting

### If you still get the 400 error:

1. **Check browser console** (F12) for detailed errors
2. **Verify all URLs match exactly** in both Supabase and Google Cloud Console
3. **Try incognito/private browsing** to rule out cache issues
4. **Check popup blocker** - ensure popups are allowed for localhost:3000

### Common Issues:

**"Popup blocked"**

- Allow popups for localhost:3000 in your browser

**"redirect_uri_mismatch"**

- Double-check that all redirect URIs match exactly in Google Cloud Console

**"unauthorized_client"**

- Ensure Google OAuth is enabled in Supabase and credentials are correct

## Production Deployment

When you deploy to production, remember to:

1. Update Site URL in Supabase to your production domain
2. Add production domain to Google Cloud Console redirect URIs
3. Update redirect URLs in Supabase to include production domain

## Files Modified

The following files have been updated to fix the OAuth issue:

- `lib/Provider/User_Provider.dart` - Fixed Google OAuth implementation
- `lib/utils/oauth_callback_processor.dart` - Added OAuth callback handling
- `lib/main.dart` - Added OAuth processing on app startup
- `lib/widgets/auth/google_auth_button.dart` - Improved error messages
