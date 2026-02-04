# Configuration Security Guide

## Overview

The `lib/config.dart` file contains sensitive API keys and credentials. It is **already excluded** from Git via `.gitignore` to prevent accidental commits.

## Setup Instructions

### For New Developers

1. Copy the example configuration:

   ```bash
   copy lib\config.example.dart lib\config.dart
   ```

2. Fill in your actual credentials in `lib/config.dart`:
   - Supabase URL and anon key
   - Chapa secret key
   - Email SMTP credentials
   - Google OAuth client ID
   - Telebirr credentials (if applicable)

3. **Never commit `lib/config.dart`** - it's already in `.gitignore`

### Verify Git Ignore

Check that config.dart is ignored:

```bash
git status
```

If `lib/config.dart` appears, run:

```bash
git rm --cached lib/config.dart
git commit -m "Remove config.dart from tracking"
```

## Security Best Practices

### 1. Environment-Specific Configuration

For production deployments, use environment variables instead of hardcoded values:

```dart
class SupabaseConfig {
  static String get url =>
    const String.fromEnvironment('SUPABASE_URL',
      defaultValue: 'YOUR_DEFAULT_URL');

  static String get anonKey =>
    const String.fromEnvironment('SUPABASE_ANON_KEY',
      defaultValue: 'YOUR_DEFAULT_KEY');
}
```

Build with environment variables:

```bash
flutter build web --dart-define=SUPABASE_URL=https://your-url.supabase.co --dart-define=SUPABASE_ANON_KEY=your-key
```

### 2. Separate Development and Production

Create different config files:

- `lib/config.dev.dart` - Development credentials
- `lib/config.prod.dart` - Production credentials (never commit)

Use conditional imports:

```dart
import 'config.dev.dart' if (dart.library.js) 'config.prod.dart';
```

### 3. Server-Side Secrets

Keep sensitive keys server-side:

- Store Chapa secret key in Supabase Edge Functions environment
- Use Supabase secrets for email credentials
- Never expose secret keys to client-side code

### 4. Rotate Keys Regularly

- Change API keys periodically
- Revoke compromised keys immediately
- Use different keys for development and production

### 5. Use .env Files for Server

For the Node.js server (`server/`), use `.env` files:

```bash
# server/.env (already in .gitignore)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your-email@gmail.com
SMTP_PASS=your-app-password
```

## What's Already Protected

✅ `lib/config.dart` is in `.gitignore`
✅ `server/.env` is in `.gitignore`
✅ `lib/config.example.dart` provides a template

## If You Accidentally Committed Secrets

1. **Immediately rotate all exposed credentials**
2. Remove from Git history:
   ```bash
   git filter-branch --force --index-filter "git rm --cached --ignore-unmatch lib/config.dart" --prune-empty --tag-name-filter cat -- --all
   ```
3. Force push (⚠️ dangerous - coordinate with team):
   ```bash
   git push origin --force --all
   ```

## Recommended: Use Supabase Vault

Store secrets in Supabase Vault and retrieve them at runtime:

```dart
final secrets = await supabase
  .from('vault')
  .select('secret')
  .eq('name', 'chapa_secret_key')
  .single();
```

## CI/CD Configuration

For automated deployments, set secrets in your CI/CD platform:

**GitHub Actions:**

```yaml
env:
  SUPABASE_URL: ${{ secrets.SUPABASE_URL }}
  SUPABASE_ANON_KEY: ${{ secrets.SUPABASE_ANON_KEY }}
```

**Vercel/Netlify:**
Add environment variables in the dashboard under Settings > Environment Variables.

## Questions?

- Check if a file is tracked: `git ls-files | grep config.dart`
- View .gitignore rules: `git check-ignore -v lib/config.dart`
- Test if ignored: `git status --ignored`
