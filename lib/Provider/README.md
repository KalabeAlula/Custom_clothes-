# Provider Documentation

## Overview

The Provider folder contains all the state management logic for the Custom Ware Clothes application using Riverpod. This folder implements the application's state management architecture, handling data flow and UI state updates across different features.

## Provider Structure

### Authentication Providers (`auth_provider.dart`)

- `UserNotifier`: Manages the current user's state
- `currentUserProvider`: Provides access to the current user
- `authUserProvider`: Handles authentication state
- `loginFormProvider`: Manages login form state
- `registrationFormProvider`: Manages registration form state
- `emailVerificationHandlerProvider`: Handles email verification
- `logoutProvider`: Manages user logout functionality

### Product Providers (`Product_provider.dart`)

- `productListProvider`: Provides list of all products
- `selectedProductProvider`: Manages currently selected product
- `productVariantsProvider`: Provides product variants for a specific product
- `allProductsProvider`: Provides all products with caching
- `allProductVariantsProvider`: Provides all product variants
- `selectedVariantProvider`: Manages selected product variant
- `productProvider`: Provides individual product by ID

### User Providers (`User_Provider.dart`)

- User profile management
- User preferences
- User settings
- User data synchronization

### Cart Providers (`cart_providers.dart`)

- Shopping cart state management
- Cart item operations
- Cart total calculations
- Cart persistence

### Order Providers (`order_providers.dart`)

- Order management
- Order status tracking
- Order history
- Order processing

### Profile Providers (`profile_provider.dart`)

- User profile state
- Profile updates
- Profile settings
- Profile data management

### Review Providers (`Review_provider.dart`)

- Product review management
- Review submission
- Review moderation
- Review display

### Payment Providers (`payment_providers.dart`)

- Payment processing
- Payment method management
- Transaction history
- Payment status tracking

### Category Providers (`category_providers.dart`)

- Product category management
- Category hierarchy
- Category filtering
- Category navigation

### Product Type Providers (`Product_type_provider.dart`)

- Product type management
- Type categorization
- Type filtering
- Type-specific operations

## Usage Examples

### Authentication

```dart
// Access current user
final user = ref.watch(currentUserProvider);

// Login
final loginState = ref.watch(loginFormProvider);

// Logout
ref.read(logoutProvider)();
```

### Products

```dart
// Get all products
final products = ref.watch(productListProvider);

// Get specific product
final product = ref.watch(productProvider(productId));

// Get product variants
final variants = ref.watch(productVariantsProvider(productId));
```

### Cart

```dart
// Access cart
final cart = ref.watch(cartProvider);

// Add to cart
ref.read(cartProvider.notifier).addItem(item);

// Remove from cart
ref.read(cartProvider.notifier).removeItem(itemId);
```

## Best Practices

1. **State Management**

   - Use appropriate provider types (StateProvider, FutureProvider, StateNotifierProvider)
   - Keep providers focused and single-responsibility
   - Implement proper error handling

2. **Performance**

   - Use caching where appropriate
   - Implement proper disposal of resources
   - Avoid unnecessary rebuilds

3. **Code Organization**

   - Group related providers in the same file
   - Use clear naming conventions
   - Document complex provider logic

4. **Error Handling**
   - Implement proper error states
   - Provide meaningful error messages
   - Handle edge cases appropriately

## Dependencies

- flutter_riverpod
- supabase_flutter
- Custom model classes from the model folder

## Integration with View Models

Providers work in conjunction with view models (defined in `view_model_provider.dart`) to handle business logic and data operations. View models are responsible for:

- Data fetching
- Data transformation
- Business logic
- API interactions

## State Updates

State updates should be handled through the appropriate provider methods:

1. For simple state: Use StateProvider
2. For complex state: Use StateNotifierProvider
3. For async operations: Use FutureProvider
4. For dependent state: Use Provider.family
