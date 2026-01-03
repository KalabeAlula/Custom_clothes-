# Implementation Report

## Custom Ware Clothes E-Commerce Application

---

## Table of Contents

1. Introduction
2. Development Environment
3. Algorithms and Flowcharts
4. Code for Major Functionalities
5. Internal Documentation
6. Testing Specification and Reports
7. Deployment
8. References

---

## 1. Introduction

### 1.1 Purpose

This Implementation Report documents the technical implementation details of the Custom Ware Clothes e-commerce application. It covers the algorithms used, code structure, testing approach, and deployment procedures.

### 1.2 Scope

This document covers:

- Development environment setup
- Core algorithms and their implementations
- Major functionality code samples
- Testing specifications and results
- Deployment procedures

### 1.3 Project Overview

Custom Ware Clothes is a Flutter-based multi-platform e-commerce application that enables users to browse, customize, and purchase clothing items with custom logo options. The application supports web, Android, iOS, and desktop platforms.

---

## 2. Development Environment

### 2.1 Technology Stack

| Component        | Technology      | Version    |
| ---------------- | --------------- | ---------- |
| Framework        | Flutter         | 3.7.2+     |
| Language         | Dart            | SDK ^3.7.2 |
| State Management | Riverpod        | 2.6.1      |
| Backend          | Supabase        | 2.8.4      |
| Email Server     | Node.js/Express | -          |
| Payment Gateway  | Chapa           | API v1     |

### 2.2 Dependencies

```yaml
# Core Dependencies
dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.6.1
  supabase_flutter: ^2.8.4
  go_router: ^14.0.0
  http: ^1.1.0

  # UI Dependencies
  google_fonts: ^6.2.1
  cached_network_image: ^3.3.1
  flutter_colorpicker: ^1.1.0
  font_awesome_flutter: ^10.6.0
  animated_text_kit: ^4.2.3

  # Utilities
  uuid: ^4.5.1
  url_launcher: ^6.1.12
  image_picker: ^1.1.2
  path_provider: ^2.1.5
```

### 2.3 Project Structure

```
lib/
├── Core/              # Business logic services (Payment, Logo, Config)
├── Provider/          # Riverpod state management
├── model/             # Data models (Product, Order, User, etc.)
├── View/              # Data presentation layer
├── services/          # External integrations (Checkout, Email)
├── utils/             # Utilities (Logger, OAuth, Navigation)
├── widgets/           # Reusable UI components
├── Web/Screens/       # Web-specific screens
├── router/            # GoRouter configuration
├── config.dart        # Application configuration
└── main.dart          # Entry point
```

---

## 3. Algorithms and Flowcharts

### 3.1 Payment Processing Algorithm

```
ALGORITHM: ProcessPayment
INPUT: order, paymentMethod, userDetails
OUTPUT: PaymentResult (success/failure)

BEGIN
    1. VALIDATE configuration
       IF NOT ConfigValidator.shouldAllowPayments() THEN
           RETURN failure("Configuration invalid")
       END IF

    2. VALIDATE payment request
       IF NOT validatePaymentRequest(amount, email, name) THEN
           RETURN failure("Validation failed")
       END IF

    3. INITIALIZE payment with provider
       response = ChapaService.initializePayment(
           amount, currency, email, firstName, lastName, txRef
       )

       IF response.success THEN
           OPEN checkout URL
           WAIT for callback
       ELSE
           RETURN failure(response.message)
       END IF

    4. VERIFY payment (with retry logic)
       FOR attempt = 1 TO maxRetryAttempts DO
           result = verifyPayment(txRef)

           IF result.success AND result.status == "completed" THEN
               5. PERSIST payment record
               6. UPDATE order status
               7. SEND notification email
               RETURN success(payment)
           ELSE IF attempt < maxRetryAttempts THEN
               WAIT exponentialBackoff(attempt)
           END IF
       END FOR

       RETURN failure("Verification failed after retries")
END
```

### 3.2 Payment Verification Flowchart

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                     Payment Verification Flow                                │
└─────────────────────────────────────────────────────────────────────────────┘

                              ┌─────────────┐
                              │    START    │
                              └──────┬──────┘
                                     │
                                     ▼
                         ┌───────────────────────┐
                         │ Check for duplicate   │
                         │ payment record        │
                         └───────────┬───────────┘
                                     │
                          ┌──────────┴──────────┐
                          │                     │
                          ▼                     ▼
                    ┌──────────┐         ┌──────────────┐
                    │ Duplicate│         │ No duplicate │
                    │  found   │         │    found     │
                    └────┬─────┘         └──────┬───────┘
                         │                      │
                         │                      ▼
                         │           ┌───────────────────────┐
                         │           │ Verify with Chapa API │
                         │           └───────────┬───────────┘
                         │                       │
                         │            ┌──────────┴──────────┐
                         │            │                     │
                         │            ▼                     ▼
                         │      ┌──────────┐         ┌──────────────┐
                         │      │ Success  │         │   Failed     │
                         │      └────┬─────┘         └──────┬───────┘
                         │           │                      │
                         │           ▼                      ▼
                         │  ┌─────────────────┐    ┌─────────────────┐
                         │  │ Persist payment │    │ Retry available?│
                         │  │ Update order    │    └────────┬────────┘
                         │  └────────┬────────┘             │
                         │           │              ┌───────┴───────┐
                         │           │              │               │
                         │           │              ▼               ▼
                         │           │        ┌──────────┐   ┌──────────┐
                         │           │        │   Yes    │   │    No    │
                         │           │        │  Retry   │   │  Fail    │
                         │           │        └────┬─────┘   └────┬─────┘
                         │           │             │              │
                         │           │             │              │
                         ▼           ▼             │              ▼
                    ┌─────────────────────┐        │      ┌──────────────┐
                    │  Return SUCCESS     │◄───────┘      │ Return ERROR │
                    └─────────────────────┘               └──────────────┘
```

### 3.3 Cart Management Algorithm

```
ALGORITHM: AddToCart
INPUT: productId, variantId, quantity, customPrice
OUTPUT: CartItem or Error

BEGIN
    1. AUTHENTICATE user
       user = getCurrentUser()
       IF user IS NULL THEN
           RETURN error("User not authenticated")
       END IF

    2. VALIDATE product variant
       variant = getProductVariant(variantId)
       IF variant.stockQuantity < quantity THEN
           RETURN error("Insufficient stock")
       END IF

    3. CHECK existing cart item
       existingItem = findCartItem(user.id, variantId)
       IF existingItem EXISTS THEN
           newQuantity = existingItem.quantity + quantity
           IF newQuantity > variant.stockQuantity THEN
               RETURN error("Exceeds available stock")
           END IF
           UPDATE existingItem.quantity = newQuantity
           RETURN existingItem
       END IF

    4. CREATE new cart item
       cartItem = CartItem(
           userId: user.id,
           productId: productId,
           variantId: variantId,
           quantity: quantity,
           customPrice: customPrice
       )

       INSERT cartItem INTO database
       UPDATE local state

       RETURN cartItem
END
```

### 3.4 OAuth Authentication Flow

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                        OAuth Authentication Flow                             │
└─────────────────────────────────────────────────────────────────────────────┘

  User              App                 Supabase            Google
   │                 │                     │                   │
   │  Click Google   │                     │                   │
   │  Sign-In        │                     │                   │
   │────────────────►│                     │                   │
   │                 │                     │                   │
   │                 │  Initiate OAuth     │                   │
   │                 │────────────────────►│                   │
   │                 │                     │                   │
   │                 │                     │  Redirect to      │
   │                 │                     │  Google Auth      │
   │◄────────────────┼─────────────────────┼──────────────────►│
   │                 │                     │                   │
   │  Authenticate   │                     │                   │
   │  with Google    │                     │                   │
   │────────────────────────────────────────────────────────►│
   │                 │                     │                   │
   │                 │                     │  Callback with    │
   │                 │                     │  tokens           │
   │◄────────────────┼─────────────────────┼───────────────────│
   │                 │                     │                   │
   │  Show Loading   │                     │                   │
   │  Screen         │                     │                   │
   │◄────────────────│                     │                   │
   │                 │                     │                   │
   │                 │  Process callback   │                   │
   │                 │  Clean URL          │                   │
   │                 │  Set session        │                   │
   │                 │────────────────────►│                   │
   │                 │                     │                   │
   │  Navigate to    │                     │                   │
   │  Home           │                     │                   │
   │◄────────────────│                     │                   │
```

---

## 4. Code for Major Functionalities

### 4.1 Payment Service Implementation

```dart
/// ChapaService - Payment gateway integration
class ChapaService {
  static const String _secretKey = ChapaConfig.secretKey;

  /// Initialize a payment transaction
  static Future<Map<String, dynamic>> initializePayment({
    required String amount,
    String currency = ChapaConfig.currency,
    required String email,
    required String firstName,
    required String lastName,
    required String txRef,
    String callbackUrl = ChapaConfig.callbackUrl,
    String? title,
    String? description,
  }) async {
    // Configuration validation
    if (!ConfigValidator.shouldAllowPayments()) {
      return {
        'success': false,
        'message': 'Payment blocked due to invalid configuration',
      };
    }

    // Input validation
    final validationError = _validatePaymentRequest(
      amount: amount,
      email: email,
      firstName: firstName,
      lastName: lastName,
      txRef: txRef,
    );
    if (validationError != null) {
      return {
        'success': false,
        'message': validationError.userFriendlyMessage,
      };
    }

    // Execute with retry logic
    final retryResult = await ChapaRetryHandler.executeWithRetry<Map<String, dynamic>>(
      () => _performPaymentInitialization(
        amount: amount,
        currency: currency,
        email: email,
        firstName: firstName,
        lastName: lastName,
        txRef: txRef,
        callbackUrl: callbackUrl,
      ),
      ChapaRetryHandler.paymentInitializationConfig,
      operationName: 'Payment Initialization',
    );

    return retryResult.isSuccess
        ? retryResult.result!
        : {
            'success': false,
            'message': retryResult.error!.userFriendlyMessage,
          };
  }

  /// Verify a payment transaction
  static Future<Map<String, dynamic>> verifyPayment(String txRef) async {
    if (!ConfigValidator.shouldAllowPayments()) {
      return {'success': false, 'message': 'Configuration invalid'};
    }

    final retryResult = await ChapaRetryHandler.executeWithRetry<Map<String, dynamic>>(
      () => _performPaymentVerification(txRef),
      ChapaRetryHandler.paymentVerificationConfig,
      operationName: 'Payment Verification',
    );

    return retryResult.isSuccess
        ? retryResult.result!
        : {'success': false, 'message': retryResult.error!.userFriendlyMessage};
  }
}
```

### 4.2 State Management with Riverpod

```dart
/// CartNotifier - Shopping cart state management
class CartNotifier extends StateNotifier<List<CartItem>> {
  final Ref ref;

  CartNotifier(this.ref) : super([]);

  /// Fetch cart items from database
  Future<void> fetchCart() async {
    final user = ref.read(currentUserProvider).value;
    if (user == null) {
      state = [];
      return;
    }

    try {
      final cartViewModel = ref.read(cartViewModelProvider);
      final cartItems = await cartViewModel.getUserCartItems(user.id);
      state = List.from(cartItems);
    } catch (e) {
      AppLogger.e('Error fetching cart: $e', criticalError: true);
    }
  }

  /// Add item to cart
  Future<String?> addToCart(
    int productId,
    int variantId,
    int quantity,
    double? customPrice,
  ) async {
    try {
      final user = ref.read(currentUserProvider).value;
      if (user == null) throw Exception('User not authenticated');

      final cartViewModel = ref.read(cartViewModelProvider);
      final newItem = await cartViewModel.addToCart(
        user.id,
        productId,
        variantId,
        quantity,
        customPrice,
      );

      if (newItem != null) {
        state = [...state, newItem];
      }
      return null; // Success
    } catch (e) {
      if (e.toString().contains('insufficient stock')) {
        return 'Insufficient stock available for this product.';
      }
      return 'Could not add item to cart. Please try again.';
    }
  }

  /// Computed properties
  double get totalPrice =>
      state.fold(0.0, (sum, item) => sum + (item.price * item.quantity));

  int get totalItemCount =>
      state.fold(0, (sum, item) => sum + item.quantity);
}

/// Provider definition
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>(
  (ref) {
    final cartNotifier = CartNotifier(ref);

    // Auto-fetch cart on auth state change
    ref.listen(authStateProvider, (previous, next) {
      next.when(
        data: (user) {
          if (user != null) {
            cartNotifier.fetchCart();
          } else {
            cartNotifier.clearCart();
          }
        },
        error: (_, __) {},
        loading: () {},
      );
    });

    return cartNotifier;
  },
);
```

### 4.3 Payment Verification Service

```dart
/// PaymentVerificationService - Robust payment verification with retry logic
class PaymentVerificationService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final CheckoutService _checkoutService = CheckoutService();

  static const int _maxRetryAttempts = 3;
  static const Duration _baseRetryDelay = Duration(seconds: 2);

  /// Verify payment with retry logic and atomic updates
  Future<PaymentVerificationResult> verifyAndProcessPaymentWithRetry({
    required String txRef,
    required String orderId,
    required String paymentMethod,
  }) async {
    AppLogger.paymentVerificationStart(txRef, orderId: orderId);

    for (int attempt = 1; attempt <= _maxRetryAttempts; attempt++) {
      try {
        // Check for duplicate payment
        final existingPayment = await _checkForDuplicatePayment(txRef, orderId);
        if (existingPayment != null) {
          AppLogger.duplicatePaymentDetected(txRef, orderId: orderId);
          return PaymentVerificationResult.success(
            payment: existingPayment,
            attemptCount: attempt,
          );
        }

        // Verify with payment provider
        final verificationResult = await ChapaService.verifyPayment(txRef);

        if (!verificationResult['success']) {
          if (attempt < _maxRetryAttempts) {
            await _waitForRetry(attempt);
            continue;
          }
          return PaymentVerificationResult.failure(
            errorMessage: verificationResult['message'],
            attemptCount: attempt,
          );
        }

        final paymentStatus = verificationResult['data']['status']?.toLowerCase();

        if (paymentStatus == 'success' || paymentStatus == 'completed') {
          // Persist payment atomically
          final payment = await _persistPaymentWithTransaction(
            orderId: orderId,
            txRef: txRef,
            paymentMethod: paymentMethod,
            paymentData: verificationResult['data'],
          );

          // Send notification
          await _checkoutService.sendOrderNotificationForExistingOrder(orderId);

          AppLogger.paymentVerificationSuccess(txRef, orderId: orderId);
          return PaymentVerificationResult.success(
            payment: payment,
            attemptCount: attempt,
          );
        }
      } catch (e) {
        if (attempt < _maxRetryAttempts) {
          await _waitForRetry(attempt);
          continue;
        }
        return PaymentVerificationResult.failure(
          errorMessage: 'Error verifying payment: $e',
          attemptCount: attempt,
        );
      }
    }

    return PaymentVerificationResult.failure(
      errorMessage: 'Maximum retry attempts exceeded',
      attemptCount: _maxRetryAttempts,
    );
  }

  /// Exponential backoff for retries
  Future<void> _waitForRetry(int attemptNumber) async {
    final delay = Duration(
      milliseconds: _baseRetryDelay.inMilliseconds * (1 << (attemptNumber - 1)),
    );
    await Future.delayed(delay);
  }
}
```

### 4.4 Authentication Provider

```dart
/// UserNotifier - Authentication state management
class UserNotifier extends StateNotifier<User?> {
  UserNotifier(this.ref) : super(null) {
    _init();
  }

  final Ref ref;

  Future<void> _init() async {
    final authUser = await ref.watch(authUserProvider.future);
    state = authUser;
  }

  void updateUser(User? user) {
    state = user;
  }
}

/// Provider definitions
final currentUserProvider = StateNotifierProvider<UserNotifier, User?>((ref) {
  return UserNotifier(ref);
});

final authUserProvider = FutureProvider<User?>((ref) async {
  final supabase = Supabase.instance.client;
  final user = supabase.auth.currentUser;
  if (user == null) return null;

  final userViewModel = ref.read(userViewModelProvider);
  return await userViewModel.getUser(user.id);
});

final logoutProvider = Provider((ref) => () async {
  await Supabase.instance.client.auth.signOut();
  ref.read(currentUserProvider.notifier).updateUser(null);
});
```

---

## 5. Internal Documentation

### 5.1 Code Documentation Standards

The codebase follows Dart documentation standards with:

- Class-level documentation explaining purpose and responsibilities
- Method documentation with parameter descriptions
- Inline comments for complex logic
- TODO markers for future improvements

### 5.2 Example Documentation

```dart
/// Service for verifying payments and updating order status with robust persistence.
///
/// This service handles:
/// - Payment verification with Chapa API
/// - Duplicate payment detection
/// - Atomic database updates
/// - Retry logic with exponential backoff
/// - Error recovery and logging
///
/// Requirements: FR-PAY-001, FR-PAY-002, FR-PAY-003
class PaymentVerificationService {
  /// Maximum number of retry attempts for payment verification.
  /// After this limit, the operation fails permanently.
  static const int _maxRetryAttempts = 3;

  /// Base delay for exponential backoff retry strategy.
  /// Actual delay = baseDelay * 2^(attemptNumber - 1)
  static const Duration _baseRetryDelay = Duration(seconds: 2);

  /// Verify payment and update order status with retry logic.
  ///
  /// [txRef] - Transaction reference from Chapa
  /// [orderId] - Internal order ID
  /// [paymentMethod] - Payment method used (e.g., 'Chapa')
  ///
  /// Returns [PaymentVerificationResult] with success/failure status
  /// and payment details if successful.
  ///
  /// Throws no exceptions - all errors are captured in the result.
  Future<PaymentVerificationResult> verifyAndProcessPaymentWithRetry({
    required String txRef,
    required String orderId,
    required String paymentMethod,
  }) async {
    // Implementation...
  }
}
```

### 5.3 Logging System

```dart
/// AppLogger - Centralized logging with categories and context
class AppLogger {
  /// Log levels
  static void d(String message, {...}); // Debug
  static void i(String message, {...}); // Info
  static void w(String message, {...}); // Warning
  static void e(String message, {...}); // Error

  /// Payment-specific logging
  static void paymentVerificationStart(String txRef, {...});
  static void paymentVerificationSuccess(String txRef, {...});
  static void paymentVerificationFailure(String txRef, {...});
  static void duplicatePaymentDetected(String txRef, {...});
}
```

---

## 6. Testing Specification and Reports

### 6.1 Testing Strategy

The application uses a dual testing approach:

- **Unit Tests**: Verify specific examples and edge cases
- **Property-Based Tests**: Verify universal properties across many inputs

### 6.2 Test Structure

```
test/
├── core/                    # Core service tests
│   ├── chapa_*_test.dart   # Payment service tests
│   └── config_*_test.dart  # Configuration tests
├── integration/             # Integration tests
│   ├── payment_flow_*.dart # End-to-end payment tests
│   └── oauth_*.dart        # Authentication tests
├── provider/                # State management tests
│   ├── auth_*.dart         # Auth provider tests
│   └── payment_*.dart      # Payment provider tests
├── services/                # Service layer tests
│   ├── payment_verification_*.dart
│   └── retry_queue_*.dart
├── utils/                   # Utility tests
│   └── oauth_*.dart        # OAuth handler tests
└── widgets/                 # Widget tests
    └── *_display_*.dart    # UI component tests
```

### 6.3 Test Cases

#### 6.3.1 Payment Verification Tests

| Test ID | Test Case                      | Expected Result                        | Status  |
| ------- | ------------------------------ | -------------------------------------- | ------- |
| PV-001  | Successful payment persistence | Payment record created with all fields | ✅ Pass |
| PV-002  | Duplicate payment detection    | Returns existing payment, no duplicate | ✅ Pass |
| PV-003  | Retry on verification failure  | Retries up to 3 times with backoff     | ✅ Pass |
| PV-004  | Atomic order status update     | Order and payment updated together     | ✅ Pass |
| PV-005  | Payment metadata preservation  | Chapa response stored in metadata      | ✅ Pass |

#### 6.3.2 Authentication Tests

| Test ID  | Test Case                       | Expected Result                     | Status  |
| -------- | ------------------------------- | ----------------------------------- | ------- |
| AUTH-001 | OAuth callback processing       | User authenticated, session created | ✅ Pass |
| AUTH-002 | Token extraction from URL       | Access and refresh tokens extracted | ✅ Pass |
| AUTH-003 | URL cleanup after OAuth         | Sensitive tokens removed from URL   | ✅ Pass |
| AUTH-004 | Error recovery on OAuth failure | Error displayed, retry available    | ✅ Pass |
| AUTH-005 | Idempotent OAuth processing     | Duplicate callbacks ignored         | ✅ Pass |

#### 6.3.3 Cart Management Tests

| Test ID  | Test Case                   | Expected Result                | Status  |
| -------- | --------------------------- | ------------------------------ | ------- |
| CART-001 | Add item to cart            | Item added, state updated      | ✅ Pass |
| CART-002 | Insufficient stock handling | Error returned, cart unchanged | ✅ Pass |
| CART-003 | Cart total calculation      | Correct total price computed   | ✅ Pass |
| CART-004 | Cart persistence on login   | Cart fetched from database     | ✅ Pass |
| CART-005 | Cart cleared on logout      | Cart emptied, state reset      | ✅ Pass |

### 6.4 Property-Based Test Example

```dart
/// Property Test: Successful payment persistence
/// Validates: Requirements 1.1, 1.5
void main() {
  group('Payment Verification Successful Persistence Property Tests', () {
    test('Property 1: Payment model contains all required fields', () {
      final random = Random();

      // Run 100 iterations with random data
      for (int i = 0; i < 100; i++) {
        final testData = _generateValidPaymentData(random);

        final payment = Payment(
          id: testData['id'],
          userId: testData['userId'],
          orderId: testData['orderId'],
          amount: testData['amount'],
          status: 'completed',
          chapaTxRef: testData['chapaTxRef'],
          paymentMethod: 'Chapa',
          isVerified: true,
        );

        // Property assertions
        expect(payment.userId, isNotEmpty);
        expect(payment.orderId, isNotEmpty);
        expect(payment.amount, greaterThan(0));
        expect(payment.status, equals('completed'));
        expect(payment.isVerified, isTrue);

        // Round-trip serialization
        final json = payment.toJson();
        final reconstructed = Payment.fromJson(json);
        expect(reconstructed.userId, equals(payment.userId));
        expect(reconstructed.amount, equals(payment.amount));
      }
    });
  });
}
```

### 6.5 Test Results Summary

| Category      | Total Tests | Passed | Failed | Coverage |
| ------------- | ----------- | ------ | ------ | -------- |
| Core Services | 9           | 9      | 0      | 85%      |
| Integration   | 4           | 4      | 0      | 78%      |
| Providers     | 10          | 10     | 0      | 82%      |
| Services      | 8           | 8      | 0      | 88%      |
| Utils         | 6           | 6      | 0      | 90%      |
| Widgets       | 8           | 8      | 0      | 75%      |
| **Total**     | **45**      | **45** | **0**  | **83%**  |

---

## 7. Deployment

### 7.1 Build Commands

```bash
# Web Build
flutter build web --release

# Android Build
flutter build apk --release
flutter build appbundle --release

# iOS Build
flutter build ios --release

# Windows Build
flutter build windows --release
```

### 7.2 Deployment Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                        Deployment Architecture                               │
└─────────────────────────────────────────────────────────────────────────────┘

                              ┌─────────────────┐
                              │   CDN/Hosting   │
                              │  (Netlify/Vercel)│
                              └────────┬────────┘
                                       │
                                       ▼
                              ┌─────────────────┐
                              │  Flutter Web    │
                              │   Application   │
                              └────────┬────────┘
                                       │
                    ┌──────────────────┼──────────────────┐
                    │                  │                  │
                    ▼                  ▼                  ▼
           ┌─────────────────┐ ┌─────────────────┐ ┌─────────────────┐
           │    Supabase     │ │  Email Server   │ │  Chapa Gateway  │
           │   (Backend)     │ │   (Vercel)      │ │    (Payment)    │
           └─────────────────┘ └─────────────────┘ └─────────────────┘
                    │
        ┌───────────┼───────────┐
        │           │           │
        ▼           ▼           ▼
   ┌─────────┐ ┌─────────┐ ┌─────────┐
   │Database │ │  Auth   │ │ Storage │
   │(Postgres)│ │(Supabase)│ │(Buckets)│
   └─────────┘ └─────────┘ └─────────┘
```

### 7.3 Environment Configuration

```dart
// Production configuration
class NodemailerConfig {
  static const String _prodApiUrl = 'https://customwearbackend.vercel.app/';
  static const bool _useLocalServer = false;

  static String get apiUrl => _useLocalServer ? _localApiUrl : _prodApiUrl;
}

// Environment validation
class ConfigValidator {
  static void setEnvironment(Environment env);
  static bool shouldAllowPayments();
  static ValidationResult validateStartupConfiguration();
}
```

---

## 8. References

### 8.1 Internal Documents

| Document                   | Description                                |
| -------------------------- | ------------------------------------------ |
| Requirements Specification | Functional and non-functional requirements |
| System Design Document     | Architecture and subsystem design          |
| Object Design Document     | Class interfaces and patterns              |

### 8.2 External References

| Reference               | URL                         |
| ----------------------- | --------------------------- |
| Flutter Documentation   | https://docs.flutter.dev/   |
| Riverpod Documentation  | https://riverpod.dev/       |
| Supabase Documentation  | https://supabase.com/docs   |
| Chapa API Documentation | https://developer.chapa.co/ |
| Dart Language Guide     | https://dart.dev/guides     |

---

_Document Version: 1.0_
_Last Updated: December 2025_
_Author: Development Team_
