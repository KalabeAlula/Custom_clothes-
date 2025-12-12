# Payment Enhancements Migration

This document describes the database migration for payment persistence enhancements as specified in task 8 of the chapa-payment-persistence-fix specification.

## Migration Files

### 1. `20241211000003_payment_enhancements_simple.sql`

The main migration file that implements all required enhancements:

- **Indexes on user_id and created_at columns** ✓
- **Metadata JSONB column for storing Chapa response data** ✓
- **Retry tracking columns (retry_count, last_retry_at, failure_reason)** ✓
- **Retry_queue table for failed operations** ✓

### 2. `verify_payment_enhancements.sql`

A verification script to ensure all enhancements are properly applied.

## Requirements Addressed

This migration addresses requirements **3.2** and **3.3** from the specification:

- **3.2**: Database failure recovery and retry processing
- **3.3**: Persistent queue storage for failed operations

## What's Included

### Payments Table Enhancements

```sql
-- New columns added:
- metadata JSONB                    -- Store Chapa/Telebirr response data
- retry_count INTEGER DEFAULT 0     -- Track retry attempts
- last_retry_at TIMESTAMPTZ        -- Last retry timestamp
- failure_reason TEXT              -- Detailed failure information
- is_verified BOOLEAN DEFAULT false -- Payment verification status
- updated_at TIMESTAMPTZ           -- Track record modifications
- tele_birr_tx_ref TEXT           -- Telebirr transaction reference
```

### Required Indexes

```sql
-- Primary indexes (as required by task):
CREATE INDEX idx_payments_user_id ON payments(user_id);
CREATE INDEX idx_payments_created_at ON payments(created_at DESC);

-- Additional performance indexes:
CREATE INDEX idx_payments_user_created ON payments(user_id, created_at DESC);
CREATE INDEX idx_payments_status ON payments(status);
-- ... and more
```

### Retry Queue Table

```sql
CREATE TABLE retry_queue (
    id UUID PRIMARY KEY,
    operation_type TEXT NOT NULL,
    payment_data JSONB NOT NULL,
    error_message TEXT NOT NULL,
    error_details JSONB,
    retry_count INTEGER DEFAULT 0,
    max_retries INTEGER DEFAULT 3,
    next_retry_at TIMESTAMPTZ NOT NULL,
    status TEXT DEFAULT 'pending',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

### Data Integrity

- **Constraints**: Ensure retry_count >= 0, valid status values
- **Triggers**: Auto-update updated_at timestamps
- **RLS Policies**: Secure access to payment and retry data

## How to Apply

### Local Development

```bash
# Apply the migration using Supabase CLI
supabase db reset

# Or apply specific migration
supabase migration up --include-all
```

### Production

```bash
# Apply to remote Supabase instance
supabase db push
```

## Verification

After applying the migration, run the verification script:

```sql
-- In Supabase SQL Editor or psql
\i supabase/migrations/verify_payment_enhancements.sql
```

Expected output:

```
NOTICE: All required columns exist in payments table ✓
NOTICE: All required columns exist in retry_queue table ✓
NOTICE: All required indexes exist ✓
NOTICE: All required constraints exist ✓
NOTICE: RLS is properly enabled on both tables ✓
```

## Testing the Migration

The migration is designed to be:

1. **Idempotent**: Can be run multiple times safely
2. **Non-destructive**: Preserves existing data
3. **Backwards compatible**: Existing code continues to work

### Manual Testing

```sql
-- Test payments table enhancements
INSERT INTO payments (user_id, amount, order_number, status, chapa_tx_ref, created_at, order_id, payment_method, metadata)
VALUES (
    auth.uid(),
    100.00,
    'TEST-001',
    'completed',
    'chapa_test_123',
    NOW(),
    gen_random_uuid(),
    'chapa',
    '{"provider": "chapa", "response_code": "success"}'::jsonb
);

-- Test retry queue
INSERT INTO retry_queue (operation_type, payment_data, error_message, next_retry_at)
VALUES (
    'payment_persistence',
    '{"payment_id": "test", "amount": 100}'::jsonb,
    'Database connection failed',
    NOW() + INTERVAL '5 minutes'
);

-- Verify indexes are being used
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM payments
WHERE user_id = auth.uid()
ORDER BY created_at DESC
LIMIT 10;
```

## Rollback (if needed)

If you need to rollback the migration:

```sql
-- Remove new columns (WARNING: This will lose data)
ALTER TABLE payments
DROP COLUMN IF EXISTS metadata,
DROP COLUMN IF EXISTS retry_count,
DROP COLUMN IF EXISTS last_retry_at,
DROP COLUMN IF EXISTS failure_reason,
DROP COLUMN IF EXISTS is_verified,
DROP COLUMN IF EXISTS updated_at,
DROP COLUMN IF EXISTS tele_birr_tx_ref;

-- Drop retry_queue table
DROP TABLE IF EXISTS retry_queue;

-- Drop indexes
DROP INDEX IF EXISTS idx_payments_user_id;
DROP INDEX IF EXISTS idx_payments_created_at;
-- ... etc
```

## Performance Impact

The migration adds several indexes which will:

- **Improve query performance** for payment history retrieval
- **Slightly increase storage** requirements (~10-15% for indexes)
- **Minimal impact on INSERT performance** (indexes are optimized)

## Security Considerations

- **RLS Policies**: Users can only access their own payment data
- **Admin Access**: Admins can manage all payments and retry queue
- **Service Role**: Backend services can manage retry queue operations

## Next Steps

After applying this migration:

1. Update application code to use new fields
2. Implement retry queue processing logic
3. Add monitoring for retry queue metrics
4. Test payment persistence with the new enhancements

## Troubleshooting

### Common Issues

1. **Permission Denied**: Ensure you have proper database permissions
2. **Index Creation Timeout**: For large tables, consider creating indexes concurrently
3. **RLS Policy Conflicts**: Check existing policies before applying

### Support

For issues with this migration, check:

1. Supabase logs for detailed error messages
2. Database connection and permissions
3. Existing data constraints that might conflict

## Related Files

- `lib/model/payment.dart` - Payment model with new fields
- `lib/model/retry_queue_entry.dart` - Retry queue model
- `lib/services/payment_verification_service.dart` - Uses enhanced persistence
- `lib/services/retry_queue_service.dart` - Processes retry queue
