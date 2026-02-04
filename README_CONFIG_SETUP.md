# Quick Setup Guide for New Developers

## Step 1: Copy Configuration Template

```bash
copy lib\config.example.dart lib\config.dart
```

## Step 2: Get Your Credentials

### Supabase

1. Go to your [Supabase Dashboard](https://app.supabase.com)
2. Select your project
3. Go to Settings > API
4. Copy the URL and anon/public key

### Chapa (Payment)

1. Sign up at [Chapa](https://dashboard.chapa.co)
2. Get your test/live secret key from the dashboard
3. Set up webhook URL in Chapa dashboard

### Google OAuth

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Create OAuth 2.0 credentials
3. Copy the Web Client ID

### Email (Gmail)

1. Enable 2-factor authentication on your Gmail
2. Generate an [App Password](https://myaccount.google.com/apppasswords)
3. Use this app password (not your regular password)

## Step 3: Fill in config.dart

Open `lib/config.dart` and replace all `YOUR_*` placeholders with your actual credentials.

## Step 4: Verify Setup

Run the app:

```bash
flutter run -d chrome
```

## Important Security Notes

- ✅ `config.dart` is already in `.gitignore`
- ❌ Never commit `config.dart` to Git
- ✅ Share credentials securely (password manager, encrypted chat)
- ❌ Never share credentials in plain text or screenshots

## Troubleshooting

**Problem:** Config file not found

```bash
# Make sure you copied the example file
copy lib\config.example.dart lib\config.dart
```

**Problem:** Git wants to commit config.dart

```bash
# Remove from Git tracking
git rm --cached lib/config.dart
```

**Problem:** Invalid credentials

- Double-check you copied the full key (no spaces)
- Verify you're using the correct environment (test vs production)
- Check Supabase/Chapa dashboard for correct values
