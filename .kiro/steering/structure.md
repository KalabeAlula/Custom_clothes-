# Project Structure

## Root Directory Layout

```
lib/                    # Flutter application code
├── Core/              # Core services and business logic
├── Provider/          # Riverpod state management
├── model/             # Data models
├── View/              # View layer (data fetching/presentation)
├── widgets/           # Reusable UI components
├── Web/               # Web-specific screens and features
├── services/          # Service layer (API, notifications)
├── utils/             # Utilities and helpers
├── config.dart        # Configuration (API keys, URLs)
├── main.dart          # App entry point
└── Route.dart         # Route definitions

server/                # Node.js email server (separate deployment)
supabase/              # Supabase configuration
├── functions/         # Edge functions
└── migrations/        # Database migrations

assets/                # Images, fonts, static files
android/               # Android platform code
ios/                   # iOS platform code
web/                   # Web platform files
windows/               # Windows platform code
linux/                 # Linux platform code
macos/                 # macOS platform code
```

## Core Directories

### `lib/Core/`

Business logic and service implementations:

- `chapa_service.dart` - Chapa payment integration
- `telebirr_service.dart` - Telebirr payment integration
- `order_processor.dart` - Order processing logic
- `logo_storage_service.dart` - Custom logo handling
- `logo_payment_processor.dart` - Logo customization payments
- `image_optimization_service.dart` - Image processing

### `lib/Provider/`

All Riverpod providers for state management:

- `auth_provider.dart` - Authentication state
- `cart_providers.dart` - Shopping cart state
- `Product_provider.dart` - Product data
- `order_providers.dart` - Order management
- `payment_providers.dart` - Payment state
- `User_Provider.dart` - User profile
- `category_providers.dart` - Product categories
- `Review_provider.dart` - Product reviews
- `logo_providers.dart` - Custom logo state

**Pattern**: Each provider file contains related providers and notifiers. Use `ref.watch()` to consume, `ref.read()` to trigger actions.

### `lib/model/`

Data models (plain Dart classes):

- `product.dart` - Product entity
- `productVarinat.dart` - Product variants (size, color)
- `cartItem.dart` - Cart item
- `order.dart` - Order entity
- `orderItem.dart` - Order line item
- `payment.dart` - Payment information
- `user.dart` - User profile
- `review.dart` - Product review
- `customLogo.dart` - Custom logo data
- `Category.dart` - Product category

**Pattern**: Models typically include `fromJson()` and `toJson()` methods for Supabase integration.

### `lib/View/`

View layer components (data fetching and presentation logic):

- `ProductView.dart` - Product display logic
- `CartView.dart` - Cart display logic
- `orderView.dart` - Order display logic
- `UserView.dart` - User profile logic
- `paymentView.dart` - Payment flow logic
- `CustomLogoView.dart` - Logo customization logic

### `lib/widgets/`

Reusable UI components organized by feature:

- `cart/` - Cart-related widgets
- `products/` - Product display widgets
- `payment/` - Payment UI components
- `landing/` - Landing page components
- `shared/` - Shared/common widgets
- `grid/` - Grid layouts
- `scroll/` - Scroll behaviors
- `text/` - Text components
- `painter/` - Custom painters

### `lib/Web/`

Web-specific screens and features:

- `Screens/` - Full page screens for web
  - Admin dashboard
  - Product pages
  - Authentication screens
  - Landing page

### `lib/services/`

Service layer for external integrations:

- `checkout_service.dart` - Checkout flow
- `order_completion_service.dart` - Order finalization
- `order_notification_service.dart` - Order notifications
- `email_service.dart` - Email integration
- `emailjs_service.dart` - EmailJS integration
- `nodemailer_service.dart` - Nodemailer integration

## Architecture Patterns

### State Management Flow

1. UI widgets consume providers via `ref.watch()`
2. User actions trigger provider methods via `ref.read()`
3. Providers update state and notify listeners
4. UI rebuilds automatically

### Data Flow

1. Models define data structure
2. Providers fetch/manage data from Supabase
3. Views handle presentation logic
4. Widgets render UI

### Naming Conventions

- Files: `snake_case.dart` or `PascalCase.dart` (mixed in this project)
- Classes: `PascalCase`
- Variables/Functions: `camelCase`
- Providers: `descriptiveNameProvider`
- Private members: `_leadingUnderscore`

## Configuration

### `lib/config.dart`

Central configuration file containing:

- `SupabaseConfig` - Database connection
- `ChapaConfig` - Chapa payment settings
- `TelebirrConfig` - Telebirr payment settings
- `EmailConfig` - SMTP settings
- `NodemailerConfig` - Email server URL

**Important**: Never commit real API keys. Use environment variables in production.

## Server Structure

### `server/`

Standalone Node.js/Express server for email:

- `index.js` - Main server file
- `.env` - Environment variables (not committed)
- `package.json` - Node dependencies

Deployed separately from Flutter app (Vercel, Heroku, etc.)

## Platform-Specific Code

- `android/` - Android Gradle configuration
- `ios/` - iOS Xcode project
- `web/` - Web manifest, index.html
- `windows/`, `linux/`, `macos/` - Desktop platform code

Generally, avoid modifying platform code unless necessary for native features.
