-- Consolidated Payment Enhancements Migration
-- This migration ensures all payment persistence enhancements are properly implemented
-- Requirements: 3.2, 3.3

-- ============================================================================
-- PAYMENTS TABLE ENHANCEMENTS
-- ============================================================================

-- Add columns to payments table (using IF NOT EXISTS for safety)
ALTER TABLE public.payments ADD COLUMN IF NOT EXISTS metadata JSONB;
ALTER TABLE public.payments ADD COLUMN IF NOT EXISTS retry_count INTEGER DEFAULT 0;
ALTER TABLE public.payments ADD COLUMN IF NOT EXISTS last_retry_at TIMESTAMP WITH TIME ZONE;
ALTER TABLE public.payments ADD COLUMN IF NOT EXISTS failure_reason TEXT;
ALTER TABLE public.payments ADD COLUMN IF NOT EXISTS is_verified BOOLEAN DEFAULT false;
ALTER TABLE public.payments ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP WITH TIME ZONE;
ALTER TABLE public.payments ADD COLUMN IF NOT EXISTS tele_birr_tx_ref TEXT;

-- Add comments for new columns
COMMENT ON COLUMN public.payments.metadata IS 'JSONB field for storing Chapa/Telebirr response data and additional payment information';
COMMENT ON COLUMN public.payments.retry_count IS 'Number of retry attempts for failed payment operations';
COMMENT ON COLUMN public.payments.last_retry_at IS 'Timestamp of the last retry attempt';
COMMENT ON COLUMN public.payments.failure_reason IS 'Detailed reason for payment failure';
COMMENT ON COLUMN public.payments.is_verified IS 'Whether the payment has been verified with the payment provider';
COMMENT ON COLUMN public.payments.tele_birr_tx_ref IS 'Telebirr transaction reference number';

-- ============================================================================
-- INDEXES FOR EFFICIENT QUERYING
-- ============================================================================

-- Primary indexes on user_id and created_at (as required by task)
CREATE INDEX IF NOT EXISTS idx_payments_user_id ON public.payments(user_id);
CREATE INDEX IF NOT EXISTS idx_payments_created_at ON public.payments(created_at DESC);

-- Additional indexes for common query patterns
CREATE INDEX IF NOT EXISTS idx_payments_order_id ON public.payments(order_id);
CREATE INDEX IF NOT EXISTS idx_payments_status ON public.payments(status);
CREATE INDEX IF NOT EXISTS idx_payments_chapa_tx_ref ON public.payments(chapa_tx_ref);
CREATE INDEX IF NOT EXISTS idx_payments_tele_birr_tx_ref ON public.payments(tele_birr_tx_ref);
CREATE INDEX IF NOT EXISTS idx_payments_is_verified ON public.payments(is_verified);
CREATE INDEX IF NOT EXISTS idx_payments_retry_count ON public.payments(retry_count);

-- Composite indexes for efficient filtering and sorting
CREATE INDEX IF NOT EXISTS idx_payments_user_created ON public.payments(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_payments_user_status ON public.payments(user_id, status);
CREATE INDEX IF NOT EXISTS idx_payments_order_status ON public.payments(order_id, status);
CREATE INDEX IF NOT EXISTS idx_payments_status_created ON public.payments(status, created_at DESC);

-- ============================================================================
-- RETRY QUEUE TABLE FOR FAILED OPERATIONS
-- ============================================================================

-- Create retry_queue table if it doesn't exist
CREATE TABLE IF NOT EXISTS public.retry_queue (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    operation_type TEXT NOT NULL,
    payment_data JSONB NOT NULL,
    error_message TEXT NOT NULL,
    error_details JSONB,
    retry_count INTEGER DEFAULT 0,
    max_retries INTEGER DEFAULT 3,
    next_retry_at TIMESTAMPTZ NOT NULL,
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'completed', 'failed')),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Add comments for retry_queue table
COMMENT ON TABLE public.retry_queue IS 'Queue for retrying failed payment operations with exponential backoff';
COMMENT ON COLUMN public.retry_queue.operation_type IS 'Type of operation (e.g., payment_persistence, payment_verification)';
COMMENT ON COLUMN public.retry_queue.payment_data IS 'JSON data containing payment information for retry';
COMMENT ON COLUMN public.retry_queue.error_message IS 'Human-readable error message';
COMMENT ON COLUMN public.retry_queue.error_details IS 'Detailed error information including stack traces';
COMMENT ON COLUMN public.retry_queue.retry_count IS 'Current number of retry attempts';
COMMENT ON COLUMN public.retry_queue.max_retries IS 'Maximum number of retry attempts before moving to dead letter queue';
COMMENT ON COLUMN public.retry_queue.next_retry_at IS 'Timestamp when next retry should be attempted';
COMMENT ON COLUMN public.retry_queue.status IS 'Current status: pending, processing, completed, or failed';

-- ============================================================================
-- RETRY QUEUE INDEXES
-- ============================================================================

-- Indexes for efficient retry queue processing
CREATE INDEX IF NOT EXISTS idx_retry_queue_status ON public.retry_queue(status);
CREATE INDEX IF NOT EXISTS idx_retry_queue_next_retry ON public.retry_queue(next_retry_at) WHERE status = 'pending';
CREATE INDEX IF NOT EXISTS idx_retry_queue_operation_type ON public.retry_queue(operation_type);
CREATE INDEX IF NOT EXISTS idx_retry_queue_created_at ON public.retry_queue(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_retry_queue_retry_count ON public.retry_queue(retry_count);

-- Composite indexes for retry processing
CREATE INDEX IF NOT EXISTS idx_retry_queue_status_next_retry ON public.retry_queue(status, next_retry_at) WHERE status = 'pending';
CREATE INDEX IF NOT EXISTS idx_retry_queue_operation_status ON public.retry_queue(operation_type, status);

-- ============================================================================
-- CONSTRAINTS AND DATA INTEGRITY
-- ============================================================================

-- Add constraints for data integrity (drop first to avoid conflicts)
ALTER TABLE public.payments DROP CONSTRAINT IF EXISTS chk_payments_retry_count_positive;
ALTER TABLE public.payments DROP CONSTRAINT IF EXISTS chk_payments_status_valid;
ALTER TABLE public.retry_queue DROP CONSTRAINT IF EXISTS chk_retry_queue_retry_count_positive;
ALTER TABLE public.retry_queue DROP CONSTRAINT IF EXISTS chk_retry_queue_max_retries_positive;

-- Add constraints
ALTER TABLE public.payments 
ADD CONSTRAINT chk_payments_retry_count_positive 
CHECK (retry_count >= 0);

ALTER TABLE public.payments 
ADD CONSTRAINT chk_payments_status_valid 
CHECK (status IN ('pending', 'completed', 'failed', 'refunded', 'cancelled'));

ALTER TABLE public.retry_queue 
ADD CONSTRAINT chk_retry_queue_retry_count_positive 
CHECK (retry_count >= 0 AND retry_count <= max_retries);

ALTER TABLE public.retry_queue 
ADD CONSTRAINT chk_retry_queue_max_retries_positive 
CHECK (max_retries > 0);

-- ============================================================================
-- TRIGGERS AND FUNCTIONS
-- ============================================================================

-- Function to update updated_at timestamp for payments
CREATE OR REPLACE FUNCTION update_payments_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function to update updated_at timestamp for retry_queue
CREATE OR REPLACE FUNCTION update_retry_queue_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Drop existing triggers to avoid conflicts
DROP TRIGGER IF EXISTS trigger_payments_updated_at ON public.payments;
DROP TRIGGER IF EXISTS trigger_retry_queue_updated_at ON public.retry_queue;

-- Create triggers
CREATE TRIGGER trigger_payments_updated_at
    BEFORE UPDATE ON public.payments
    FOR EACH ROW
    EXECUTE FUNCTION update_payments_updated_at();

CREATE TRIGGER trigger_retry_queue_updated_at
    BEFORE UPDATE ON public.retry_queue
    FOR EACH ROW
    EXECUTE FUNCTION update_retry_queue_updated_at();

-- ============================================================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================================================

-- Enable RLS on both tables
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.retry_queue ENABLE ROW LEVEL SECURITY;

-- Drop existing policies to recreate them
DROP POLICY IF EXISTS "Allow admins to manage payments" ON public.payments;
DROP POLICY IF EXISTS "Users can view their own payments" ON public.payments;
DROP POLICY IF EXISTS "Users can create their own payments" ON public.payments;
DROP POLICY IF EXISTS "Users can update their own payments" ON public.payments;
DROP POLICY IF EXISTS "Service role can manage retry queue" ON public.retry_queue;
DROP POLICY IF EXISTS "Users can view own retry entries" ON public.retry_queue;

-- Payments table policies
CREATE POLICY "Allow admins to manage payments" 
    ON public.payments 
    FOR ALL
    TO authenticated
    USING (auth.uid() IN (
        SELECT id FROM public.users WHERE role IN ('admin', 'super_admin')
    ))
    WITH CHECK (auth.uid() IN (
        SELECT id FROM public.users WHERE role IN ('admin', 'super_admin')
    ));

CREATE POLICY "Users can view their own payments" 
    ON public.payments 
    FOR SELECT
    TO authenticated
    USING (user_id = auth.uid());

CREATE POLICY "Users can create their own payments" 
    ON public.payments 
    FOR INSERT
    TO authenticated
    WITH CHECK (user_id = auth.uid());

CREATE POLICY "Users can update their own payments" 
    ON public.payments 
    FOR UPDATE
    TO authenticated
    USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

-- Retry queue policies
CREATE POLICY "Service role can manage retry queue" 
    ON public.retry_queue
    FOR ALL 
    USING (auth.role() = 'service_role');

CREATE POLICY "Admins can manage retry queue" 
    ON public.retry_queue
    FOR ALL
    TO authenticated
    USING (auth.uid() IN (
        SELECT id FROM public.users WHERE role IN ('admin', 'super_admin')
    ));

-- ============================================================================
-- DATA MIGRATION AND CLEANUP
-- ============================================================================

-- Update existing payment records with default values for new fields
UPDATE public.payments 
SET 
    updated_at = COALESCE(updated_at, created_at),
    retry_count = COALESCE(retry_count, 0),
    is_verified = COALESCE(is_verified, 
        CASE 
            WHEN status = 'completed' THEN true 
            ELSE false 
        END
    )
WHERE updated_at IS NULL OR retry_count IS NULL OR is_verified IS NULL;

-- ============================================================================
-- PERFORMANCE OPTIMIZATIONS
-- ============================================================================

-- Analyze tables to update statistics for query planner
ANALYZE public.payments;
ANALYZE public.retry_queue;

-- ============================================================================
-- VERIFICATION QUERIES (for testing)
-- ============================================================================

-- These queries can be used to verify the migration was successful
-- (They are commented out to prevent execution during migration)

/*
-- Verify payments table structure
SELECT column_name, data_type, is_nullable, column_default
FROM information_schema.columns 
WHERE table_name = 'payments' AND table_schema = 'public'
ORDER BY ordinal_position;

-- Verify retry_queue table structure  
SELECT column_name, data_type, is_nullable, column_default
FROM information_schema.columns 
WHERE table_name = 'retry_queue' AND table_schema = 'public'
ORDER BY ordinal_position;

-- Verify indexes
SELECT indexname, indexdef 
FROM pg_indexes 
WHERE tablename IN ('payments', 'retry_queue') 
AND schemaname = 'public'
ORDER BY tablename, indexname;

-- Verify constraints
SELECT constraint_name, constraint_type, table_name
FROM information_schema.table_constraints
WHERE table_name IN ('payments', 'retry_queue')
AND table_schema = 'public'
ORDER BY table_name, constraint_name;
*/