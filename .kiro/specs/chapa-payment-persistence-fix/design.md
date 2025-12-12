# Design Document

## Overview

This design addresses the payment persistence issues in the Custom Ware Clothes application by implementing robust payment verification, reliable database persistence, and a user-friendly interface for viewing payment history. The solution focuses on ensuring no successful payments are lost and providing users with clear visibility into their transaction history.

## Architecture

The payment persistence system follows a layered architecture:

1. **Presentation Layer**: Paid Transactions Tab UI component
2. **Service Layer**: Enhanced PaymentVerificationService with retry logic
3. **Data Layer**: Improved database operations with transaction safety
4. **Integration Layer**: Robust Chapa API integration with error handling

The system uses an event-driven approach where payment completion triggers a series of verification and persistence operations with comprehensive error handling and retry mechanisms.

## Components and Interfaces

### Enhanced PaymentVerificationService

**Purpose**: Manages payment verification and database persistence with robust error handling

**Key Methods**:

- `verifyAndProcessPaymentWithRetry()`: Main verification method with retry logic
- `persistPaymentWithTransaction()`: Atomic database operations
- `handlePaymentVerificationFailure()`: Error recovery and logging
- `checkForDuplicatePayment()`: Prevents duplicate payment records

**Dependencies**: ChapaService, SupabaseClient, Logger

### PaidTransactionsTab Widget

**Purpose**: Displays user payment history in a clean, organized interface

**Key Features**:

- Paginated payment list with infinite scroll
- Search and filter capabilities
- Detailed payment information display
- Navigation to order details

**State Management**: Uses Riverpod providers for payment data

### PaymentPersistenceProvider

**Purpose**: Manages payment data state and provides reactive updates

**Key Methods**:

- `fetchUserPayments()`: Retrieves user payment history
- `refreshPaymentStatus()`: Updates payment status in real-time
- `searchPayments()`: Filters payments by criteria

### RetryQueue Service

**Purpose**: Handles failed payment persistence operations for retry

**Key Features**:

- Exponential backoff retry logic
- Persistent queue storage
- Automatic retry on app restart
- Dead letter queue for permanent failures

## Data Models

### Enhanced Payment Model

```dart
class Payment {
  final int id;
  final String userId;
  final String orderId;
  final double amount;
  final String orderNumber;
  final String status;
  final String chapaTxRef;
  final String paymentMethod;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? metadata;

  // Additional fields for better tracking
  final int retryCount;
  final String? failureReason;
  final bool isVerified;
}
```

### PaymentVerificationResult Model

```dart
class PaymentVerificationResult {
  final bool success;
  final Payment? payment;
  final String? errorMessage;
  final int attemptCount;
  final DateTime timestamp;
  final Map<String, dynamic>? chapaResponse;
}
```

## Correctness Properties

_A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees._

Property 1: Successful payment persistence
_For any_ successful Chapa payment verification, a corresponding payment record should exist in the database with all required fields populated
**Validates: Requirements 1.1, 1.5**

Property 2: Atomic order and payment updates
_For any_ successful payment verification, both the order status should be updated to 'completed' AND a payment record should exist, or neither should occur
**Validates: Requirements 1.2**

Property 3: Payment verification retry behavior
_For any_ payment verification that fails, the system should retry exactly 3 times with exponential backoff and log each failure
**Validates: Requirements 1.3, 3.1**

Property 4: Duplicate payment prevention
_For any_ payment with the same chapa_tx_ref and order_id, only one payment record should exist in the database regardless of insertion attempts
**Validates: Requirements 1.4**

Property 5: User payment display completeness
_For any_ user with completed payments, the paid transactions tab should display all payments belonging to that user
**Validates: Requirements 2.1**

Property 6: Payment record display completeness
_For any_ payment record displayed in the UI, all required fields (transaction reference, amount, date, payment method, order details) should be visible
**Validates: Requirements 2.2**

Property 7: Payment chronological ordering
_For any_ list of payment records displayed, they should be sorted by creation date in descending order (newest first)
**Validates: Requirements 2.4**

Property 8: Payment navigation behavior
_For any_ payment record clicked in the UI, the system should navigate to the corresponding order detail view
**Validates: Requirements 2.5**

Property 9: Database failure recovery
_For any_ database insertion failure during payment persistence, the system should log the error with full context and queue the payment for retry
**Validates: Requirements 3.2, 3.3**

Property 10: Payment conflict resolution
_For any_ conflicting payment data for the same transaction, the system should resolve using the most recent successful verification timestamp
**Validates: Requirements 3.5**

Property 11: Payment verification logging
_For any_ payment verification operation, the system should log the transaction reference, timestamp, and operation result
**Validates: Requirements 4.1, 4.2, 4.3**

Property 12: Retry operation logging
_For any_ payment operation that requires retry, each retry attempt should be logged with the attempt number and reason for retry
**Validates: Requirements 4.5**

## Error Handling

### Payment Verification Failures

- **Network Timeouts**: Implement exponential backoff with maximum 3 retries
- **Invalid Responses**: Log detailed error information and mark payment as failed
- **API Rate Limits**: Implement proper backoff and retry after rate limit reset

### Database Persistence Failures

- **Connection Issues**: Queue payments for retry with persistent storage
- **Constraint Violations**: Handle duplicate key errors gracefully
- **Transaction Failures**: Implement proper rollback and retry logic

### UI Error States

- **Loading Failures**: Display user-friendly error messages with retry options
- **Empty States**: Show appropriate messaging when no payments exist
- **Network Errors**: Provide offline indicators and retry mechanisms

## Testing Strategy

### Unit Testing

- Test individual service methods with mocked dependencies
- Verify error handling paths and edge cases
- Test data model validation and serialization

### Property-Based Testing

The system will use the `test` package with custom property testing utilities for Dart/Flutter. Each correctness property will be implemented as a property-based test that:

- Generates random valid payment data
- Executes the system operation
- Verifies the expected property holds
- Runs a minimum of 100 iterations per property

### Integration Testing

- Test complete payment verification flows
- Verify database transactions and rollbacks
- Test UI interactions and navigation flows

### End-to-End Testing

- Test complete user journeys from payment to persistence
- Verify cross-service communication
- Test error recovery scenarios

## Implementation Notes

### Database Schema Enhancements

The existing `payments` table structure is adequate but may benefit from:

- Adding indexes on `user_id` and `created_at` for efficient querying
- Adding a `metadata` JSONB column for storing additional Chapa response data
- Adding retry tracking fields (`retry_count`, `last_retry_at`)

### Performance Considerations

- Implement pagination for payment history to handle large datasets
- Use database indexes for efficient sorting and filtering
- Cache frequently accessed payment data

### Security Considerations

- Ensure payment data is properly encrypted at rest
- Implement proper access controls for payment viewing
- Log security-relevant events for audit trails
