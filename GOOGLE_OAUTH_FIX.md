# Google OAuth PKCE Fix

## Problem

Getting `POST https://ugalvkgvvczccdgvxbgp.supabase.co/auth/v1/token?grant_type=pkce 400 (Bad Request)` when trying to sign in with Google.

## Root Cause

The issue is caused by:

1. Incorrect redirect URL configuration in Supabase
2. Missing PKCE flow handling for web applications
3. Improper OAuth callback processing

## Solution

### 1. Supabase Dashboard Configuration

Go to your Supabase Dashboard → Authentication → URL Configuration:

**Site URL:** `https://your-domain.com` (or your actual domain)

**Redirect URLs:** Add these URLs:

```
https://your-domain.com
https://your-domain.com/
https://your-domain.com/#/
http://localhost:3000
http://localhost:3000/
http://localhost:3000/#/
```

### 2. Google Cloud Console Configuration

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Navigate to APIs & Services → Credentials
3. Edit your OAuth 2.0 Client ID
4. Add these to **Authorized redirect URIs**:

```
https://ugalvkgvvczccdgvxbgp.supabase.co/auth/v1/callback
https://your-domain.com
https://your-domain.com/
http://localhost:3000
http://localhost:3000/
```

### 3. Code Changes Made

#### Updated Google Auth Implementation

- Fixed redirect URL to use proper hash routing for Flutter web
- Added proper PKCE flow handling
- Improved error handling and retry logic

#### Added OAuth Callback Processor

- Created `lib/utils/oauth_callback_processor.dart` to handle OAuth callbacks
- Processes authentication tokens from URL parameters
- Cleans up URL after successful authentication

#### Updated Main App

- Added OAuth callback processing on app startup
- Improved error handling for routing failures

### 4. Testing the Fix

1. **Clear browser cache and cookies** for your domain
2. **Restart your Flutter app**: `flutter run -d chrome`
3. Try Google sign-in again

### 5. Debugging Steps

If the issue persists:

1. **Check browser console** (F12) for detailed error messages
2. **Verify Supabase configuration**:
   - Ensure redirect URLs are correctly set
   - Check that Google OAuth is enabled
3. **Test with different browsers** to rule out browser-specific issues
4. **Check network tab** to see the exact request/response

### 6. Common Issues and Solutions

**Issue:** Still getting 400 error
**Solution:** Double-check redirect URLs in both Supabase and Google Cloud Console

**Issue:** Popup blocked
**Solution:** Allow popups for your domain in browser settings

**Issue:** CORS errors
**Solution:** Ensure your domain is properly configured in Supabase Site URL

**Issue:** Token expired
**Solution:** Clear browser storage and try again

### 7. Production Deployment

When deploying to production:

1. Update Site URL in Supabase to your production domain
2. Add production domain to Google Cloud Console redirect URIs
3. Update redirect URLs in Supabase to include production domain

## Files Modified

- `lib/Provider/User_Provider.dart` - Updated Google OAuth implementation
- `lib/utils/oauth_callback_processor.dart` - New OAuth callback handler
- `lib/main.dart` - Added OAuth callback processing on startup
