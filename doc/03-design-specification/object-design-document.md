# Object Design Document (ODD)

## Custom Ware Clothes E-Commerce Application

---

## Table of Contents

1. Introduction/Overview
2. Design Trade-offs and Guidelines
3. Packages
4. Class Interfaces
5. References
6. Annexes

---

## 1. Introduction/Overview

### 1.1 Purpose

This Object Design Document (ODD) describes the detailed object-level design of the Custom Ware Clothes application. It specifies the decomposition of subsystems into packages and classes, and defines the public interfaces of each class.

### 1.2 Scope

This document covers:

- Package organization and dependencies
- Class interfaces and responsibilities
- Design patterns used
- Naming conventions and guidelines

### 1.3 Design Guidelines

| Guideline         | Description                                             |
| ----------------- | ------------------------------------------------------- |
| Naming Convention | PascalCase for classes, camelCase for methods/variables |
| File Naming       | snake_case.dart (preferred) or PascalCase.dart          |
| Immutability      | Prefer immutable data models with copyWith()            |
| Null Safety       | Use Dart's sound null safety                            |
| Error Handling    | Use try-catch with specific exception types             |
| Logging           | Use AppLogger for consistent logging                    |

---

## 2. Design Trade-offs and Guidelines

### 2.1 Trade-offs

| Decision                          | Alternative       | Rationale                                   |
| --------------------------------- | ----------------- | ------------------------------------------- |
| Riverpod over Provider            | Provider, Bloc    | Better testability, code generation support |
| StateNotifier over ChangeNotifier | ChangeNotifier    | Immutable state, better debugging           |
| Static services over singletons   | Singleton pattern | Simpler testing, no global state            |
| JSON serialization over code gen  | json_serializable | Simpler setup, fewer dependencies           |
| Manual routing over auto_route    | auto_route        | More control, simpler for this scale        |

### 2.2 Boundary Cases

| Scenario                | Handling                       |
| ----------------------- | ------------------------------ |
| Empty cart checkout     | Prevent with UI validation     |
| Payment timeout         | Retry with exponential backoff |
| Network failure         | Show error, allow retry        |
| Invalid product variant | Fallback to default, log error |
| Session expiry          | Redirect to login              |
| Duplicate payment       | Check existing before creating |

### 2.3 Exception Handling

```dart
// Standard exception handling pattern
try {
  final result = await someOperation();
  return Result.success(result);
} on SpecificException catch (e) {
  AppLogger.e('Specific error: $e');
  return Result.failure(e.message);
} catch (e) {
  AppLogger.e('Unexpected error: $e');
  return Result.failure('An unexpected error occurred');
}
```

---

## 3. Packages

### 3.1 Package Structure

```
lib/
├── Core/                    # Core business logic services
├── Provider/                # Riverpod state management
├── model/                   # Data models
├── View/                    # View layer (data presentation)
├── services/                # External service integrations
├── utils/                   # Utility functions and helpers
├── widgets/                 # Reusable UI components
│   ├── auth/               # Authentication widgets
│   ├── cart/               # Cart widgets
│   ├── landing/            # Landing page widgets
│   ├── navigation/         # Navigation widgets
│   ├── payment/            # Payment widgets
│   ├── products/           # Product widgets
│   └── shared/             # Shared/common widgets
├── Web/                     # Web-specific screens
│   └── Screens/
│       ├── admin/          # Admin dashboard
│       ├── auth/           # Authentication screens
│       ├── checkout/       # Checkout flow
│       ├── contact/        # Contact page
│       ├── Landing/        # Landing page
│       ├── order/          # Order screens
│       ├── payment/        # Payment screens
│       ├── products/       # Product screens
│       ├── profile/        # User profile
│       └── reviews/        # Review screens
├── router/                  # Routing configuration
├── config.dart             # Application configuration
├── main.dart               # Entry point
└── Route.dart              # Route definitions
```

### 3.2 Package Dependencies

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        Package Dependencies                              │
└─────────────────────────────────────────────────────────────────────────┘

                              ┌─────────────┐
                              │   main.dart │
                              └──────┬──────┘
                                     │
                    ┌────────────────┼────────────────┐
                    │                │                │
                    ▼                ▼                ▼
            ┌─────────────┐  ┌─────────────┐  ┌─────────────┐
            │   config    │  │   router    │  │  Provider   │
            └─────────────┘  └──────┬──────┘  └──────┬──────┘
                                    │                │
                                    ▼                │
                             ┌─────────────┐        │
                             │ Web/Screens │        │
                             └──────┬──────┘        │
                                    │               │
                    ┌───────────────┼───────────────┤
                    │               │               │
                    ▼               ▼               ▼
            ┌─────────────┐  ┌─────────────┐  ┌─────────────┐
            │   widgets   │  │    View     │  │    Core     │
            └──────┬──────┘  └──────┬──────┘  └──────┬──────┘
                   │                │                │
                   └────────────────┼────────────────┘
                                    │
                    ┌───────────────┼───────────────┐
                    │               │               │
                    ▼               ▼               ▼
            ┌─────────────┐  ┌─────────────┐  ┌─────────────┐
            │    model    │  │  services   │  │    utils    │
            └─────────────┘  └─────────────┘  └─────────────┘
```

### 3.3 Package Descriptions

#### 3.3.1 model Package

**Purpose**: Contains all data model classes representing domain entities.

**Dependencies**: None (pure Dart)

**Classes**:

- Product, ProductVariant
- User
- Order, OrderItem
- CartItem
- Payment
- Review
- CustomLogo
- Category

#### 3.3.2 Provider Package

**Purpose**: Contains Riverpod providers for state management.

**Dependencies**: model, View, Core, flutter_riverpod

**Providers**:

- AuthProvider, UserProvider
- ProductProvider, CategoryProvider
- CartProvider
- OrderProvider
- PaymentProvider, PaymentPersistenceProvider
- ReviewProvider
- LogoProvider
- ColorMappingProvider

#### 3.3.3 Core Package

**Purpose**: Contains core business logic and service implementations.

**Dependencies**: model, config, http, supabase_flutter

**Services**:

- ChapaService, TelebirrService
- OrderProcessor
- LogoStorageService, LogoPaymentProcessor
- ImageOptimizationService
- ConfigValidator
- ChapaErrorHandler, ChapaRetryHandler

#### 3.3.4 services Package

**Purpose**: Contains external service integrations.

**Dependencies**: model, Core, supabase_flutter

**Services**:

- CheckoutService
- PaymentVerificationService
- OrderCompletionService
- OrderNotificationService
- EmailService, NodemailerService
- RetryQueueService

#### 3.3.5 View Package

**Purpose**: Contains view layer classes for data presentation.

**Dependencies**: model, supabase_flutter

**Views**:

- ProductView
- CartView
- OrderView
- UserView
- PaymentView
- CustomLogoView

#### 3.3.6 widgets Package

**Purpose**: Contains reusable UI components.

**Dependencies**: model, Provider, flutter

**Sub-packages**:

- auth/ - GoogleAuthButton, login forms
- cart/ - CartWidget, CartItemCard
- landing/ - LandingNavBar, HeroSection
- navigation/ - NavigationShell, MobileBottomNavBar
- payment/ - PaidTransactionsTab
- products/ - ProductCard, VariantSelector
- shared/ - AppDrawer, LoadingIndicator

#### 3.3.7 utils Package

**Purpose**: Contains utility functions and helpers.

**Dependencies**: Minimal

**Utilities**:

- AppLogger
- ResponsiveUtils
- PasswordResetUtils
- OAuthCallbackHandler
- ErrorRecoveryManager
- NavigationHelper

---

## 4. Class Interfaces

### 4.1 Model Classes

#### 4.1.1 Product

```dart
class Product {
  // Attributes
  final int id;
  final String name;
  final List<Color> availableColors;
  final String description;
  final double price;
  final List<String> sizes;
  final String imageUrl;
  final DateTime createdAt;
  final String? category;
  final int? stockQuantity;

  // Constructors
  Product({required ...});
  factory Product.create({required ...});
  factory Product.fromJson(Map<String, dynamic> json);

  // Methods
  Map<String, dynamic> toJson();
  Product copyWith({...});

  // Computed Properties
  String get formattedPrice;
  bool get isOutOfStock;
  bool hasSize(String size);
  bool hasColor(Color color);
}
```

#### 4.1.2 User

```dart
class User {
  // Attributes
  final String id;
  final String? email;
  final String? fullName;
  final String? phone;
  final String? address;
  final DateTime? createdAt;
  final String? role;
  final DateTime? lastLogin;

  // Constructors
  User({required this.id, ...});
  factory User.fromJson(Map<String, dynamic> json);

  // Methods
  Map<String, dynamic> toJson();
  User copyWith({...});
}
```

#### 4.1.3 Order

```dart
class Order {
  // Attributes
  final String id;
  final String userId;
  final String email;
  final String fullName;
  final List<OrderItem> items;
  final double totalPrice;
  final String status;
  final String paymentStatus;
  final String? chapaTxRef;
  final String? teleBirrTxRef;
  final String paymentMethod;
  final DateTime? orderDate;
  final String? shippingAddress;

  // Constructors
  Order({required ...});
  factory Order.fromJson(Map<String, dynamic> json);

  // Methods
  Map<String, dynamic> toJson();
  Order copyWith({...});
}
```

#### 4.1.4 CartItem

```dart
class CartItem {
  // Attributes
  final int id;
  final Product product;
  final int productVariantId;
  final int quantity;
  final double? customPrice;
  final String userId;
  final Color color;
  final String size;

  // Constructors
  CartItem({required ...});
  factory CartItem.fromJson(Map<String, dynamic> json);

  // Methods
  Map<String, dynamic> toJson();
  CartItem copyWith({...});

  // Computed Properties
  double get price;
  double get totalPrice;
  String get formattedTotalPrice;
}
```

#### 4.1.5 Payment

```dart
class Payment {
  // Attributes
  final int id;
  final String userId;
  final String orderId;
  final double amount;
  final String orderNumber;
  final String status;
  final String? chapaTxRef;
  final String? teleBirrTxRef;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? paymentMethod;
  final Map<String, dynamic>? metadata;
  final int retryCount;
  final DateTime? lastRetryAt;
  final String? failureReason;
  final bool isVerified;

  // Constructors
  Payment({required ...});
  factory Payment.fromJson(Map<String, dynamic> json);

  // Methods
  Map<String, dynamic> toJson();
  Payment copyWith({...});
}
```

#### 4.1.6 Review

```dart
class Review {
  // Attributes
  final String id;
  final String userId;
  final int productId;
  final int rating;
  final String review;
  final DateTime createdAt;
  final bool? isVerifiedPurchase;
  final int? helpfulVotes;

  // Constructors
  Review({required ...});
  factory Review.fromJson(Map<String, dynamic> json);

  // Methods
  Map<String, dynamic> toJson();
  Review copyWith({...});

  // Computed Properties
  bool get isPositive => rating >= 4;
  bool get isNegative => rating <= 2;
}
```

#### 4.1.7 CustomLogo

```dart
class CustomLogo {
  // Attributes
  final String id;
  final String userId;
  final String? orderId;
  final String fileName;
  final String publicUrl;
  final bool isPaid;
  final DateTime createdAt;
  final double? positionX;
  final double? positionY;
  final double? width;
  final double? height;

  // Constructors
  CustomLogo({required ...});
  factory CustomLogo.fromJson(Map<String, dynamic> json);

  // Methods
  Map<String, dynamic> toJson();
  CustomLogo copyWith({...});

  // Computed Properties
  bool get hasPosition => positionX != null && positionY != null;
  bool get hasDimensions => width != null && height != null;
}
```

#### 4.1.8 Category

```dart
class Category {
  // Attributes
  final int id;
  final String name;

  // Constructors
  Category({required this.id, required this.name});
  factory Category.fromJson(Map<String, dynamic> json);

  // Methods
  Map<String, dynamic> toJson();
  Category copyWith({int? id, String? name});
}
```

#### 4.1.9 OrderItem

```dart
class OrderItem {
  // Attributes
  final int productId;
  final int productVariantId;
  final String name;
  final double price;
  final int quantity;
  final Color color;
  final String size;

  // Constructors
  OrderItem({required ...});
  factory OrderItem.fromJson(Map<String, dynamic> json);

  // Methods
  Map<String, dynamic> toJson();
  OrderItem copyWith({...});

  // Computed Properties
  double get totalPrice => price * quantity;
  String get colorHex => colorToHex(color);
}
```

#### 4.1.10 ProductVariant

```dart
class ProductVariant {
  // Attributes
  final int id;
  final int productId;
  final Color color;
  final String size;
  final int stockQuantity;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Constructors
  ProductVariant({required ...});
  factory ProductVariant.fromJson(Map<String, dynamic> json);

  // Methods
  Map<String, dynamic> toJson();
  ProductVariant copyWith({...});

  // Computed Properties
  bool get isInStock => stockQuantity > 0;
  String get colorHex => color.toHex();

  // Equality
  @override
  bool operator ==(Object other);
  @override
  int get hashCode;
}
```

### 4.2 Provider Classes

#### 4.2.1 AuthProvider

```dart
// User State Notifier
class UserNotifier extends StateNotifier<User?> {
  UserNotifier(this.ref) : super(null);
  final Ref ref;

  // Methods
  Future<void> _init();
  void updateUser(User? user);
}

// Providers
final currentUserProvider = StateNotifierProvider<UserNotifier, User?>;
final authUserProvider = FutureProvider<User?>;
final loginFormProvider = StateNotifierProvider<LoginFormNotifier, LoginFormState>;
final registrationFormProvider = StateNotifierProvider<RegistrationFormNotifier, RegistrationFormState>;
final emailVerificationHandlerProvider = Provider<EmailVerificationHandler>;
final logoutProvider = Provider<Future<void> Function()>;
```

#### 4.2.2 CartNotifier

```dart
class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier(this.ref) : super([]);
  final Ref ref;

  // Methods
  Future<void> fetchCart();
  Future<String?> addToCart(int productId, int variantId, int quantity, double? customPrice);
  Future<void> removeFromCart(int cartItemId);
  Future<void> updateQuantity(int cartItemId, int newQuantity);
  Future<void> clearCart();

  // Computed Properties
  double get totalPrice;
  int get totalItemCount;
}

// Provider
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>;
final quantityProvider = StateProvider<int>;
```

#### 4.2.3 ProductProvider

```dart
// Providers
final productListProvider = FutureProvider<List<Product>>;
final selectedProductProvider = StateProvider<Product?>;
final productVariantsProvider = FutureProvider.family<List<ProductVariant>, int>;
final allProductsProvider = FutureProvider<List<Product>>;
final allProductVariantsProvider = FutureProvider<List<ProductVariant>>;
final selectedVariantProvider = StateProvider<ProductVariant?>;
final productProvider = FutureProvider.family<Product?, int>;
```

#### 4.2.4 OrderProvider

```dart
// Order Creation State
class OrderCreationState {
  final bool isLoading;
  final String? error;
  final Order? createdOrder;

  OrderCreationState copyWith({...});
}

// Order Creation Notifier
class OrderCreationNotifier extends StateNotifier<OrderCreationState> {
  OrderCreationNotifier(this.ref) : super(OrderCreationState());
  final Ref ref;

  // Methods
  Future<void> createOrder({required String shippingAddress});
}

// Providers
final userOrdersProvider = FutureProvider<List<Order>>;
final orderCreationProvider = StateNotifierProvider<OrderCreationNotifier, OrderCreationState>;
final paidOrdersWithLogosProvider = FutureProvider<List<PaidOrderWithLogo>>;
```

### 4.3 Core Service Classes

#### 4.3.1 ChapaService

```dart
class ChapaService {
  // Static Methods
  static Future<Map<String, dynamic>> initializePayment({
    required String amount,
    String currency,
    required String email,
    required String firstName,
    required String lastName,
    required String txRef,
    String callbackUrl,
    String? title,
    String? description,
  });

  static Future<Map<String, dynamic>> verifyPayment(String txRef);
  static Future<bool> openCheckoutUrl(String url);

  // Private Methods
  static Future<Map<String, dynamic>> _performPaymentInitialization({...});
  static Future<Map<String, dynamic>> _performPaymentVerification(String txRef);
  static ChapaError? _validatePaymentRequest({...});
}
```

#### 4.3.2 LogoStorageService

```dart
class LogoStorageService {
  // Attributes
  final SupabaseClient _supabase;
  final String _temporaryBucket = 'temp-logos';
  final String _finalBucket = 'custom-uploads';
  final Uuid _uuid;

  // Methods
  Future<String> storeTemporaryLogo(Uint8List logoBytes, String userId);
  Future<String> finalizeLogo(String tempFileName, String userId, String orderId);
  Future<void> deleteTemporaryLogo(String fileName);
}
```

#### 4.3.3 ConfigValidator

```dart
class ConfigValidator {
  // Static Methods
  static bool shouldAllowPayments();
  static bool validateChapaConfig();
  static bool validateSupabaseConfig();
  static List<String> getConfigurationErrors();
}
```

### 4.4 Service Classes

#### 4.4.1 PaymentVerificationService

```dart
class PaymentVerificationService {
  // Attributes
  final SupabaseClient _supabase;
  final CheckoutService _checkoutService;
  static const int _maxRetryAttempts = 3;
  static const Duration _baseRetryDelay;

  // Methods
  Future<PaymentVerificationResult> verifyAndProcessPaymentWithRetry({
    required String txRef,
    required String orderId,
    required String paymentMethod,
  });

  Future<bool> verifyAndProcessPayment({...}); // Legacy
  Future<bool> isOrderPaid(String orderId);
  Future<Payment?> getOrderPayment(String orderId);
  Future<List<Payment>> getUserPayments(String userId);
  Future<Payment?> getPaymentByTxRef(String txRef);

  // Private Methods
  Future<Payment?> _checkForDuplicatePayment(String txRef, String orderId);
  Future<Payment> _persistPaymentWithTransaction({...});
  Future<void> _handlePaymentVerificationFailure(String orderId, String? status, int attemptCount);
  Future<void> _waitForRetry(int attemptNumber);
}
```

#### 4.4.2 CheckoutService

```dart
class CheckoutService {
  // Attributes
  final SupabaseClient _supabase;
  final OrderCompletionService _orderCompletionService;

  // Methods
  Future<bool> processSuccessfulCheckout({
    required Order order,
    required Payment payment,
    CustomLogo? customLogo,
  });

  Future<Map<String, dynamic>?> getOrderNotificationData(String orderId);
  Future<bool> sendOrderNotificationForExistingOrder(String orderId);
}
```

#### 4.4.3 RetryQueueService

```dart
class RetryQueueService {
  // Methods
  Future<String> queueFailedPaymentOperation({
    required String operationType,
    required Map<String, dynamic> paymentData,
    required String errorMessage,
    Map<String, dynamic>? errorDetails,
  });

  Future<List<RetryQueueEntry>> getPendingRetries();
  Future<void> processRetryQueue();
  Future<void> markRetryComplete(String entryId);
  Future<void> markRetryFailed(String entryId, String errorMessage);
}
```

### 4.5 Utility Classes

#### 4.5.1 AppLogger

```dart
class AppLogger {
  // Log Levels
  static void d(String message, {...}); // Debug
  static void i(String message, {...}); // Info
  static void w(String message, {...}); // Warning
  static void e(String message, {...}); // Error

  // Payment-specific logging
  static void paymentVerificationStart(String txRef, {...});
  static void paymentVerificationSuccess(String txRef, {...});
  static void paymentVerificationFailure(String txRef, {...});
  static void paymentPersistenceStart(String txRef, {...});
  static void paymentPersistenceSuccess(String txRef, {...});
  static void paymentPersistenceFailure(String txRef, {...});
  static void duplicatePaymentDetected(String txRef, {...});
  static void retryQueueEntry(String operationType, {...});
}
```

#### 4.5.2 ResponsiveUtils

```dart
class ResponsiveUtils {
  // Static Methods
  static bool isMobile(BuildContext context);
  static bool isTablet(BuildContext context);
  static bool isDesktop(BuildContext context);
  static double getScreenWidth(BuildContext context);
  static double getScreenHeight(BuildContext context);
  static EdgeInsets getResponsivePadding(BuildContext context);
}
```

#### 4.5.3 OAuthCallbackHandler

```dart
class OAuthCallbackHandler {
  // Methods
  Future<bool> handleCallback(Uri uri);
  Future<void> processAuthCallback(String accessToken, String refreshToken);
  bool isOAuthCallback(Uri uri);
  Map<String, String> extractTokens(Uri uri);
}
```

### 4.6 View Classes

#### 4.6.1 ProductView

```dart
class ProductView {
  // Attributes
  final SupabaseClient _supabase;

  // Methods
  Future<List<Product>> getAllProducts();
  Future<Product?> getProductById(int id);
  Future<List<Product>> getProductsByCategory(int categoryId);
  Future<List<Product>> searchProducts(String query);
}
```

#### 4.6.2 CartView

```dart
class CartView {
  // Attributes
  final SupabaseClient _supabase;

  // Methods
  Future<List<CartItem>> getUserCartItems(String userId);
  Future<CartItem?> addToCart(String userId, int productId, int variantId, int quantity, double? customPrice);
  Future<void> updateCartItem(CartItem item);
  Future<void> removeFromCart(int cartItemId);
  Future<void> clearCart(String userId);
}
```

#### 4.6.3 OrderView

```dart
class OrderView {
  // Attributes
  final SupabaseClient _supabase;

  // Methods
  Future<List<Order>> getUserOrders(String userId);
  Future<List<Order>> getAllOrders();
  Future<Order?> getOrderById(String orderId);
  Future<Order?> createOrder(Order order);
  Future<void> updateOrderStatus(String orderId, String status);
}
```

#### 4.6.4 CustomLogoView

```dart
class CustomLogoView {
  // Attributes
  final SupabaseClient _supabase;

  // Methods
  Future<CustomLogo?> getLogoForOrder(String orderId);
  Future<List<CustomLogo>> getUserLogos(String userId);
  Future<CustomLogo?> createLogo(CustomLogo logo);
  Future<void> updateLogo(CustomLogo logo);
  Future<void> deleteLogo(String logoId);
}
```

```

---

## 5. References

### 5.1 Internal Documents

| Document                             | Description                                |
| ------------------------------------ | ------------------------------------------ |
| Requirements Specification (SRS)     | Functional and non-functional requirements |
| System Design Document (SDD)         | Architecture and subsystem design          |
| Database Schema                      | Supabase table definitions                 |

### 5.2 External References

| Reference                                                                 | Description                    |
| ------------------------------------------------------------------------- | ------------------------------ |
| [Flutter Documentation](https://docs.flutter.dev/)                        | Official Flutter documentation |
| [Riverpod Documentation](https://riverpod.dev/)                           | State management library       |
| [Supabase Documentation](https://supabase.com/docs)                       | Backend services               |
| [Chapa API Documentation](https://developer.chapa.co/)                    | Payment gateway integration    |
| [Dart Language Tour](https://dart.dev/guides/language/language-tour)      | Dart language reference        |

### 5.3 Design Patterns Used

| Pattern          | Usage                                          |
| ---------------- | ---------------------------------------------- |
| Provider Pattern | State management via Riverpod                  |
| Repository       | Data access abstraction in View classes        |
| Factory          | Object creation via fromJson() methods         |
| Singleton        | Supabase client instance                       |
| Observer         | State change notifications via StateNotifier   |
| Strategy         | Payment method selection (Chapa/Telebirr)      |
| Retry            | Payment verification with exponential backoff  |

---

## 6. Annexes

### 6.1 Class Diagram Summary

```

┌─────────────────────────────────────────────────────────────────────────────┐
│ Model Layer │
├─────────────────────────────────────────────────────────────────────────────┤
│ Product ◄──── ProductVariant │
│ │ │
│ ▼ │
│ CartItem ────► OrderItem ────► Order ────► Payment │
│ │ │
│ ▼ │
│ CustomLogo │
│ │
│ User ◄──── Review │
│ │
│ Category │
└─────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────┐
│ Provider Layer │
├─────────────────────────────────────────────────────────────────────────────┤
│ AuthProvider ────► UserNotifier │
│ CartProvider ────► CartNotifier │
│ ProductProvider │
│ OrderProvider ────► OrderCreationNotifier │
│ PaymentProvider │
│ ReviewProvider │
│ LogoProvider │
└─────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────┐
│ Service Layer │
├─────────────────────────────────────────────────────────────────────────────┤
│ ChapaService ◄──── ChapaErrorHandler │
│ │ ChapaRetryHandler │
│ ▼ │
│ PaymentVerificationService ────► CheckoutService │
│ │ │ │
│ ▼ ▼ │
│ RetryQueueService OrderCompletionService │
│ │ │
│ ▼ │
│ EmailService │
│ │
│ LogoStorageService │
│ ConfigValidator │
└─────────────────────────────────────────────────────────────────────────────┘

```

### 6.2 State Management Flow

```

┌─────────────────────────────────────────────────────────────────────────────┐
│ Riverpod State Flow │
└─────────────────────────────────────────────────────────────────────────────┘

┌──────────┐ ref.watch() ┌──────────────┐
│ Widget │ ◄────────────────── │ Provider │
└────┬─────┘ └──────┬───────┘
│ │
│ ref.read() │ state update
│ │
▼ ▼
┌──────────────┐ ┌──────────────────┐
│ StateNotifier│ ◄──────────── │ View/Service │
└──────────────┘ data fetch └──────────────────┘
│
│ Supabase query
▼
┌──────────────────┐
│ Database │
└──────────────────┘

```

### 6.3 Payment Processing Sequence

```

┌─────────────────────────────────────────────────────────────────────────────┐
│ Payment Verification Flow │
└─────────────────────────────────────────────────────────────────────────────┘

User CheckoutPage ChapaService PaymentVerification Database
│ │ │ │ │
│ Pay Now │ │ │ │
│────────────────►│ │ │ │
│ │ initializePayment │ │
│ │─────────────────►│ │ │
│ │ │ │ │
│ │ checkout_url │ │ │
│ │◄─────────────────│ │ │
│ │ │ │ │
│ Redirect to Chapa │ │ │
│◄────────────────│ │ │ │
│ │ │ │ │
│ Payment Complete (callback) │ │ │
│────────────────►│ │ │ │
│ │ │ verifyPayment │ │
│ │ │───────────────────►│ │
│ │ │ │ check duplicate│
│ │ │ │────────────────►│
│ │ │ │ │
│ │ │ │ persist payment│
│ │ │ │────────────────►│
│ │ │ │ │
│ │ │ PaymentResult │ │
│ │ │◄───────────────────│ │
│ │ │ │ │
│ Success Page │ │ │ │
│◄────────────────│ │ │ │

```

### 6.4 Error Handling Categories

| Category       | Examples                          | Handling Strategy                |
| -------------- | --------------------------------- | -------------------------------- |
| Validation     | Invalid email, empty fields       | Show inline error, prevent submit|
| Network        | Timeout, connection refused       | Retry with backoff, show message |
| Authentication | Session expired, invalid token    | Redirect to login                |
| Authorization  | Insufficient permissions          | Show access denied message       |
| Business Logic | Out of stock, duplicate payment   | Show specific error, suggest fix |
| Database       | Constraint violation, not found   | Log error, show generic message  |
| Payment        | Transaction failed, timeout       | Queue for retry, notify user     |

### 6.5 Naming Conventions Summary

| Element          | Convention      | Example                          |
| ---------------- | --------------- | -------------------------------- |
| Class            | PascalCase      | `ProductVariant`, `CartNotifier` |
| Method           | camelCase       | `addToCart()`, `verifyPayment()` |
| Variable         | camelCase       | `totalPrice`, `isLoading`        |
| Constant         | camelCase       | `maxRetryAttempts`               |
| Private member   | _leadingUnderscore | `_supabase`, `_init()`        |
| Provider         | descriptiveNameProvider | `cartProvider`, `authUserProvider` |
| File (preferred) | snake_case      | `cart_providers.dart`            |
| File (legacy)    | PascalCase      | `Product_provider.dart`          |

---

*Document Version: 1.0*
*Last Updated: December 2025*
*Author: Development Team*
```
