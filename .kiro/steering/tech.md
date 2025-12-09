# Tech Stack

## Framework & Language

- **Flutter** 3.7.2+ (Dart SDK)
- Multi-platform support (Web, Android, iOS, Windows, macOS, Linux)

## State Management

- **Riverpod** (flutter_riverpod, hooks_riverpod)
- Provider pattern for all state management
- StateNotifier for complex state logic

## Backend & Services

- **Supabase** - Database, authentication, file storage, edge functions
- **Node.js/Express** - Email notification server (deployed separately)
- **Nodemailer** - Email delivery

## Key Dependencies

- `supabase_flutter` - Backend integration
- `flutter_riverpod` - State management
- `google_fonts` - Typography
- `cached_network_image` - Image caching
- `image_picker` - File uploads
- `url_launcher` - External links
- `http` - API requests
- `uuid` - Unique identifiers
- `flutter_colorpicker` - Color selection

## Payment Integrations

- Chapa (Ethiopian payment gateway)
- Telebirr (Ethiopian mobile money)

## Common Commands

### Development

```bash
# Install dependencies
flutter pub get

# Run on web (development)
flutter run -d chrome

# Run on specific device
flutter run -d <device-id>

# List available devices
flutter devices

# Hot reload (r in terminal)
# Hot restart (R in terminal)
```

### Building

```bash
# Build for web
flutter build web

# Build for Android
flutter build apk
flutter build appbundle

# Build for iOS
flutter build ios

# Build for Windows
flutter build windows
```

### Testing & Analysis

```bash
# Run tests
flutter test

# Analyze code
flutter analyze

# Format code
dart format .

# Check for outdated packages
flutter pub outdated
```

### Server (Email Service)

```bash
# Navigate to server directory
cd server

# Install dependencies
npm ci --only=production

# Start server (development)
npm start

# Start server (production)
NODE_ENV=production node index.js

# Test SMTP configuration
node smtp-check.js
```

## Configuration Files

- `pubspec.yaml` - Flutter dependencies and assets
- `lib/config.dart` - API keys and service configuration
- `server/.env` - Email server environment variables
- `analysis_options.yaml` - Linting rules

## Code Style

- Follow Dart style guide
- Use `flutter_lints` package rules
- PascalCase for classes, camelCase for variables/functions
- Prefer const constructors where possible
