# Folder Structure Guide

This document explains the purpose and function of each major folder in the Custom Ware Clothes project.

## `lib/` - Main Application Code

The core Flutter application containing all Dart code.

### `lib/Core/`

**Purpose**: Business logic and core service implementations

Contains the critical business services that power the application:

- **Payment Services**: `chapa_service.dart`, `telebirr_service.dart` - Handle payment gateway integrations
- **Order Processing**: `order_processor.dart` - Manages order creation and fulfillment logic
- **Logo Management**: `logo_storage_service.dart`, `logo_payment_processor.dart` - Handle custom logo uploads and payments
- **Image Processing**: `image_optimization_service.dart` - Optimizes images for performance
- **Error Handling**: `chapa_error_handler.dart`, `chapa_retry_handler.dart` - Robust error recovery
- **Configuration**: `config_validator.dart` - Validates app configuration at startup

**When to use**: Add new files here when implementing core business logic that doesn't fit into UI or state management.

### `lib/Provider/`

**Purpose**: State management using Riverpod

All application state is managed through providers in this folder:

- **Authentication**: `auth_provider.dart` - User login/logout state
- **Shopping**: `cart_providers.dart` - Shopping cart state
- **Products**: `Product_provider.dart`, `category_providers.dart` - Product catalog state
- **Orders**: `order_providers.dart` - Order history and tracking
- **Payments**: `payment_providers.dart`, `payment_persistence_provider.dart` - Payment flow state
- **User Data**: `User_Provider.dart`, `profile_provider.dart` - User profile information
- **Reviews**: `Review_provider.dart` - Product reviews
- **Custom Features**: `logo_providers.dart`, `color_mapping_provider.dart` - Logo customization
- **Navigation**: `mobile_nav_provider.dart` - Mobile navigation state
- **Background Tasks**: `retry_queue_provider.dart` - Failed operation retry logic

**Pattern**: Providers expose state via `StateNotifier` or simple providers. UI components consume with `ref.watch()` and trigger actions with `ref.read()`.

### `lib/model/`

**Purpose**: Data models and entities

Plain Dart classes representing business entities:

- **E-commerce**: `product.dart`, `productVarinat.dart`, `Category.dart`
- **Shopping**: `cartItem.dart`, `order.dart`, `orderItem.dart`
- **Payments**: `payment.dart`, `payment_verification_result.dart`
- **Users**: `user.dart`, `review.dart`
- **Custom Features**: `customLogo.dart`, `paid_order_with_logo.dart`
- **System**: `retry_queue_entry.dart`, `contact_message.dart`, `navigation_item.dart`
- **Utilities**: `color_mapping.dart`, `example_data.dart`

**Pattern**: Models include `fromJson()` and `toJson()` for Supabase serialization. Keep models immutable where possible.

### `lib/View/`

**Purpose**: View layer - data fetching and presentation logic

Bridges between providers and UI widgets:

- `ProductView.dart` - Product display and filtering logic
- `CartView.dart` - Cart display and manipulation
- `orderView.dart` - Order display and status tracking
- `paymentView.dart` - Payment flow coordination
- `UserView.dart` - User profile display
- `CustomLogoView.dart` - Logo customization interface
- `ReviewView.dart` - Review display and submission
- `ContactMessageView.dart` - Contact form handling

**When to use**: Add view files when you need complex presentation logic that doesn't belong in widgets or providers.

### `lib/widgets/`

**Purpose**: Reusable UI components

Organized by feature area:

- **`auth/`** - Authentication UI (login forms, Google sign-in button)
- **`cart/`** - Shopping cart widgets
- **`products/`** - Product cards, grids, detail views
- **`payment/`** - Payment forms, transaction displays
- **`landing/`** - Landing page components (hero, promo sections, nav bar)
- **`navigation/`** - Navigation shells, bottom nav, responsive wrappers
- **`shared/`** - Common widgets (buttons, drawers, keep-alive pages)
- **`grid/`** - Grid layout components
- **`scroll/`** - Custom scroll behaviors
- **`text/`** - Text styling components
- **`painter/`** - Custom painters for graphics
- **`utils/`** - Widget utilities

**Pattern**: Keep widgets focused and reusable. Extract common UI patterns into shared widgets.

### `lib/Web/`

**Purpose**: Web-specific screens and features

Full-page screens optimized for web:

- **`Screens/Landing/`** - Landing page
- **`Screens/auth/`** - Login, signup, password reset
- **`Screens/products/`** - Product catalog, customizable products
- **`Screens/admin/`** - Admin dashboard (orders, products, stock, transactions)
- **`Screens/checkout/`** - Checkout flow, success page
- **`Screens/profile/`** - User profile management
- **`Screens/order/`** - Order details and history
- **`Screens/payment/`** - Payment history
- **`Screens/reviews/`** - Review pages
- **`Screens/contact/`** - Contact form
- **`Screens/about/`** - About page

**Note**: Despite the name, many screens work across platforms with responsive design.

### `lib/services/`

**Purpose**: Service layer for external integrations and complex operations

- **Email**: `email_service.dart`, `emailjs_service.dart`, `nodemailer_service.dart` - Email notifications
- **Checkout**: `checkout_service.dart` - Checkout flow orchestration
- **Orders**: `order_completion_service.dart`, `order_notification_service.dart` - Order processing
- **Payments**: `payment_verification_service.dart` - Payment verification and persistence
- **Background**: `retry_queue_service.dart` - Retry failed operations
- **Notifications**: `purchase_notification_service.dart` - Purchase notifications
- **Export**: `csv_export_service.dart`, `csv_export_io.dart`, `csv_export_web.dart` - Data export

**When to use**: Add services for complex operations involving multiple providers or external APIs.

### `lib/utils/`

**Purpose**: Utility functions and helpers

- **Navigation**: `navigation_helper.dart` - Navigation utilities
- **OAuth**: `oauth_callback_handler.dart`, `oauth_callback_processor.dart` - OAuth flow handling
- **URL**: `url_cleaner.dart`, `url_parameter_analyzer.dart` - URL manipulation
- **Password**: `password_reset_utils.dart` - Password reset helpers
- **Responsive**: `responsive_utils.dart` - Responsive design utilities
- **Error Handling**: `error_recovery_manager.dart` - Error recovery logic
- **Logging**: `logger.dart` - Application logging
- **State**: `loading_state.dart` - Loading state management

### `lib/router/`

**Purpose**: Routing configuration

- `app_router.dart` - Main router configuration
- `route_paths.dart` - Route path constants
- `route_extras.dart` - Route metadata and extras

### `lib/features/`

**Purpose**: Feature modules (currently minimal)

Contains `Products/` subfolder for product-specific features. This folder can be expanded for feature-based architecture.

### Root `lib/` Files

- **`main.dart`** - Application entry point, initializes app
- **`config.dart`** - Configuration (API keys, URLs, environment settings)
- **`Route.dart`** - Legacy route definitions (being migrated to `router/`)
- **`LoadingScreen.dart`** - Initial loading screen

---

## `test/` - Test Suite

Comprehensive test coverage for the application.

### `test/core/`

**Purpose**: Tests for core business logic

- `chapa_service_integration_test.dart` - Chapa payment integration tests
- `chapa_*_property_test.dart` - Property-based tests for Chapa error handling, timeouts, retries
- `config_validator_*_test.dart` - Configuration validation tests

### `test/provider/`

**Purpose**: Tests for state management

- `auth_provider_test.dart` - Authentication state tests
- `payment_persistence_*_property_test.dart` - Payment persistence tests
- `paid_orders_*_property_test.dart` - Order filtering and sorting tests
- `password_reset_*_test.dart` - Password reset flow tests
- `error_recovery_property_test.dart` - Error recovery tests

### `test/services/`

**Purpose**: Tests for service layer

- `payment_verification_*_property_test.dart` - Payment verification tests (atomicity, retries, duplicates)
- `retry_queue_*_property_test.dart` - Retry queue tests (conflict resolution, failure recovery)
- `retry_operation_logging_property_test.dart` - Logging tests

### `test/utils/`

**Purpose**: Tests for utility functions

- `oauth_callback_handler_test.dart` - OAuth callback handling
- `url_parameter_analyzer_test.dart` - URL parameter parsing
- `password_reset_flow_verification_test.dart` - Password reset utilities
- `error_recovery_manager_test.dart` - Error recovery
- `logging_system_demo_test.dart` - Logging system
- `token_extraction_property_test.dart` - Token extraction

### `test/widgets/`

**Purpose**: Widget and UI tests

- `*_display_completeness_property_test.dart` - Tests for complete data display
- `payment_navigation_behavior_property_test.dart` - Navigation behavior
- `large_order_balance_display_property_test.dart` - Edge case display tests

### `test/integration/`

**Purpose**: Integration tests

- `payment_flow_integration_test.dart` - End-to-end payment flow
- `password_reset_*_test.dart` - Password reset integration tests

### `test/main_test.dart`

Basic app initialization test.

**Testing Strategy**: The project uses property-based testing extensively to verify invariants and edge cases.

---

## `server/` - Email Notification Server

Standalone Node.js/Express server for sending emails via Nodemailer.

### Structure

- **`index.js`** - Main Express server with email endpoints
- **`package.json`** - Node.js dependencies (express, nodemailer, cors, dotenv)
- **`.env`** - Environment variables (SMTP credentials, port)
- **`.env.example`** - Template for environment variables
- **`vercel.json`** - Vercel deployment configuration

### Purpose

Handles email notifications that can't be sent directly from Flutter:

- Order confirmations
- Contact form submissions
- Purchase notifications

### Deployment

Deployed separately from the Flutter app (Vercel, Heroku, Railway, etc.). The Flutter app calls this server's API endpoints.

### Key Files

- **`test-email.js`** - Test script for email functionality
- **`test-email-simple.js`** - Simple email test
- **`smtp-check.js`** - SMTP configuration validator
- **`start-production.bat/sh`** - Production startup scripts
- **`Procfile`** - Heroku deployment configuration

### Documentation

- `README.md` - Server overview
- `SETUP.md` - Setup instructions
- `HOW_TO_USE.md` - Usage guide
- `DEPLOYMENT.md` - Deployment instructions

---

## Other Important Folders

### `supabase/`

**Purpose**: Supabase backend configuration

- **`functions/`** - Edge functions (serverless functions)
  - `chapa-webhook/` - Chapa payment webhook handler
  - `send-contact-notification/` - Contact form notification
- **`migrations/`** - Database schema migrations
  - `current_database_tables.sql` - Current schema
- **`templates/`** - Email templates for auth flows
  - Password reset, email verification, magic links, etc.

### `assets/`

**Purpose**: Static assets (images, logos)

Contains product images, logos, and other static files referenced in the app.

### `doc/`

**Purpose**: Project documentation

- **`01-project-proposal/`** - Initial project proposal
- **`02-requirements-specification/`** - Requirements document
- **`03-design-specification/`** - System and object design documents
- **`04-implementation-report/`** - Implementation details
- **`05-user-manual/`** - User guide
- **`06-final-report/`** - Final project report
- **`templates/`** - Documentation templates

### Platform Folders

- **`android/`** - Android platform code (Gradle, Kotlin)
- **`ios/`** - iOS platform code (Xcode, Swift)
- **`web/`** - Web platform files (index.html, manifest.json, favicon)
- **`windows/`** - Windows platform code (CMake, C++)
- **`linux/`** - Linux platform code (CMake, C++)
- **`macos/`** - macOS platform code (Xcode, Swift)

**Note**: Generally avoid modifying these unless adding native platform features.

### Build & Configuration Folders

- **`.dart_tool/`** - Dart tooling cache (generated)
- **`build/`** - Build outputs (generated)
- **`.git/`** - Git repository data
- **`.idea/`** - IntelliJ/Android Studio settings
- **`.vscode/`** - VS Code settings
- **`.kiro/`** - Kiro AI assistant configuration
  - `steering/` - AI guidance rules
  - `specs/` - Feature specifications
  - `settings/` - Tool settings
- **`node_modules/`** - Node.js dependencies (for server)
- **`.netlify/`**, **`.vercel/`** - Deployment configurations

---

## Quick Reference

### Adding New Features

1. **Model** → Define data structure in `lib/model/`
2. **Provider** → Create state management in `lib/Provider/`
3. **Service** (if needed) → Add business logic in `lib/Core/` or `lib/services/`
4. **View** (if needed) → Add presentation logic in `lib/View/`
5. **Widgets** → Create UI components in `lib/widgets/`
6. **Screen** → Compose full screen in `lib/Web/Screens/`
7. **Tests** → Add tests in corresponding `test/` subfolder

### Common Patterns

- **State Management**: Provider → StateNotifier → UI
- **Data Flow**: Supabase → Provider → View → Widget
- **Navigation**: `navigation_helper.dart` or `app_router.dart`
- **Error Handling**: Try-catch → `error_recovery_manager.dart` → User feedback
- **Async Operations**: FutureProvider or AsyncValue in Riverpod

---

## Summary

The project follows a layered architecture:

- **Data Layer**: `lib/model/`, Supabase
- **Business Logic**: `lib/Core/`, `lib/services/`
- **State Management**: `lib/Provider/`
- **Presentation**: `lib/View/`, `lib/widgets/`, `lib/Web/`
- **Infrastructure**: `server/`, `supabase/`, platform folders
- **Quality Assurance**: `test/`

This structure promotes separation of concerns, testability, and maintainability.
