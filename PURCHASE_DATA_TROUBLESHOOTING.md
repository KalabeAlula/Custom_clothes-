# Purchase Data Storage Troubleshooting Guide

## Issue: Purchase data not being stored after payment completion

### Root Cause

The application was missing proper payment webhook handlers to process successful payments and update the database.

### What Was Fixed

#### 1. Created Payment Webhook Handlers

- **Chapa Webhook**: `supabase/functions/chapa-webhook/index.ts`
- **Telebirr Webhook**: `supabase/functions/telebirr-webhook/index.ts`

These webhooks:

- Receive payment notifications from payment providers
- Update order status from "pending" to "completed"
- Create payment records in the `payments` table
- Handle both successful and failed payments

#### 2. Added Payment Verification Service

- **File**: `lib/services/payment_verification_service.dart`
- Verifies payments with payment providers
- Updates order and payment status
- Sends order notification emails

#### 3. Fixed Order Creation

- **Issue**: Order ID was hardcoded as '0' instead of letting database generate UUID
- **Fix**: Changed to empty string to let database auto-generate
- **File**: `lib/Web/Screens/checkout/checkout_page.dart`

#### 4. Enhanced Checkout Success Page

- Added payment verification on success page
- Shows real-time payment status
- **File**: `lib/Web/Screens/checkout/checkout_success_page.dart`

#### 5. Database Schema Updates

- Added `telebirr_tx_ref` column to orders table
- **Migration**: `supabase/migrations/20241211000000_add_telebirr_tx_ref.sql`

### Deployment Steps

#### 1. Deploy Database Migration

```bash
supabase db push
```

#### 2. Deploy Edge Functions

```bash
# Deploy both webhook functions
supabase functions deploy chapa-webhook
supabase functions deploy telebirr-webhook
```

#### 3. Update Payment Provider Webhooks

Update your payment provider settings to point to:

- **Chapa**: `https://your-project-id.supabase.co/functions/v1/chapa-webhook`
- **Telebirr**: `https://your-project-id.supabase.co/functions/v1/telebirr-webhook`

#### 4. Update Flutter App

```bash
flutter pub get
flutter run -d chrome  # for testing
flutter build web      # for production
```

### How It Works Now

#### Payment Flow

1. **Order Creation**: Order created with "pending" status
2. **Payment Redirect**: User redirected to payment provider
3. **Payment Processing**: User completes payment
4. **Webhook Notification**: Payment provider calls our webhook
5. **Database Update**: Webhook updates order status and creates payment record
6. **Email Notification**: Order confirmation email sent
7. **Success Page**: User sees verified payment status

#### Data Storage

- **Orders Table**: Stores order details with proper UUID
- **Order Items Table**: Stores individual items in the order
- **Payments Table**: Stores payment transaction details
- **Custom Logos Table**: Links logos to orders when applicable

### Testing the Fix

#### 1. Test Order Creation

```dart
// Check that orders are created with proper UUIDs
final order = await orderView.createOrder(testOrder);
assert(order != null);
assert(order.id.isNotEmpty);
assert(order.id != '0');
```

#### 2. Test Payment Verification

```dart
// Test payment verification service
final verificationService = PaymentVerificationService();
final verified = await verificationService.verifyAndProcessPayment(
  txRef: 'test-tx-ref',
  orderId: 'test-order-id',
  paymentMethod: 'Chapa',
);
assert(verified == true);
```

#### 3. Test Webhook Endpoints

```bash
# Test Chapa webhook
curl -X POST https://your-project-id.supabase.co/functions/v1/chapa-webhook \
  -H "Content-Type: application/json" \
  -d '{"tx_ref":"test-ref","status":"success","amount":"100.00"}'

# Test Telebirr webhook
curl -X POST https://your-project-id.supabase.co/functions/v1/telebirr-webhook \
  -H "Content-Type: application/json" \
  -d '{"tx_ref":"test-ref","status":"success","amount":"100.00"}'
```

### Monitoring and Debugging

#### 1. Check Supabase Logs

- Go to Supabase Dashboard > Edge Functions
- Check logs for webhook execution
- Look for any errors in payment processing

#### 2. Database Queries

```sql
-- Check recent orders
SELECT * FROM orders ORDER BY order_date DESC LIMIT 10;

-- Check payment records
SELECT * FROM payments ORDER BY created_at DESC LIMIT 10;

-- Check orders without payments
SELECT o.* FROM orders o
LEFT JOIN payments p ON o.id = p.order_id
WHERE p.id IS NULL AND o.status = 'completed';
```

#### 3. Flutter Debug Logs

- Check console for payment verification messages
- Look for order creation success/failure logs
- Monitor webhook response handling

### Common Issues and Solutions

#### Issue: Webhook not receiving calls

**Solution**: Verify webhook URLs in payment provider settings

#### Issue: Order status not updating

**Solution**: Check webhook function logs and database permissions

#### Issue: Payment record not created

**Solution**: Verify payment table schema and webhook logic

#### Issue: Email notifications not sent

**Solution**: Check email service configuration and order completion service

### Configuration Checklist

- [ ] Database migration deployed
- [ ] Webhook functions deployed
- [ ] Payment provider webhook URLs updated
- [ ] Flutter app rebuilt and deployed
- [ ] Email service configured
- [ ] Supabase environment variables set
- [ ] Payment provider API keys configured

### Support

If issues persist:

1. Check Supabase function logs
2. Verify payment provider webhook configuration
3. Test with small amounts first
4. Monitor database for order/payment creation
5. Check email service logs for notification delivery
