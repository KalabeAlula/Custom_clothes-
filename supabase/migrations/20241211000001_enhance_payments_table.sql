-- Enhance payments table with metadata, retry tracking, and additional fields
-- This migration adds the missing fields to match the Payment model

-- Add missing columns to payments table
ALTER TABLE public.payments 
ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP WITH TIME ZONE,
ADD COLUMN IF NOT EXISTS tele_birr_tx_ref TEXT,
ADD COLUMN IF NOT EXISTS metadata JSONB,
ADD COLUMN IF NOT EXISTS retry_count INTEGER DEFAULT 0,
ADD COLUMN IF NOT EXISTS last_retry_at TIMESTAMP WITH TIME ZONE,
ADD COLUMN IF NOT EXISTS failure_reason TEXT,
ADD COLUMN IF NOT EXISTS is_verified BOOLEAN DEFAULT false;

-- Update the id column to be auto-incrementing if it's not already
-- First check if the sequence exists, if not create it
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_sequences WHERE schemaname = 'public' AND sequencename = 'payments_id_seq') THEN
        CREATE SEQUENCE public.payments_id_seq;
        ALTER TABLE public.payments ALTER COLUMN id SET DEFAULT nextval('public.payments_id_seq');
        -- Set the sequence to start from the current max id + 1
        PERFORM setval('public.payments_id_seq', COALESCE((SELECT MAX(id) FROM public.payments), 0) + 1);
    END IF;
END $$;

-- Create indexes for efficient querying
CREATE INDEX IF NOT EXISTS idx_payments_user_id ON public.payments(user_id);
CREATE INDEX IF NOT EXISTS idx_payments_created_at ON public.payments(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_payments_order_id ON public.payments(order_id);
CREATE INDEX IF NOT EXISTS idx_payments_status ON public.payments(status);
CREATE INDEX IF NOT EXISTS idx_payments_chapa_tx_ref ON public.payments(chapa_tx_ref);
CREATE INDEX IF NOT EXISTS idx_payments_tele_birr_tx_ref ON public.payments(tele_birr_tx_ref);
CREATE INDEX IF NOT EXISTS idx_payments_is_verified ON public.payments(is_verified);
CREATE INDEX IF NOT EXISTS idx_payments_retry_count ON public.payments(retry_count);

-- Create composite indexes for common query patterns
CREATE INDEX IF NOT EXISTS idx_payments_user_created ON public.payments(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_payments_user_status ON public.payments(user_id, status);
CREATE INDEX IF NOT EXISTS idx_payments_order_status ON public.payments(order_id, status);

-- Add constraints for data integrity
DO $$
BEGIN
    -- Add retry count constraint if it doesn't exist
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE constraint_name = 'chk_payments_retry_count_positive' 
        AND table_name = 'payments'
    ) THEN
        ALTER TABLE public.payments 
        ADD CONSTRAINT chk_payments_retry_count_positive 
        CHECK (retry_count >= 0);
    END IF;

    -- Add status constraint if it doesn't exist
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE constraint_name = 'chk_payments_status_valid' 
        AND table_name = 'payments'
    ) THEN
        ALTER TABLE public.payments 
        ADD CONSTRAINT chk_payments_status_valid 
        CHECK (status IN ('pending', 'completed', 'failed', 'refunded', 'cancelled'));
    END IF;
END $$;

-- Update existing records to have default values for new fields
UPDATE public.payments 
SET 
    updated_at = created_at,
    retry_count = 0,
    is_verified = CASE 
        WHEN status = 'completed' THEN true 
        ELSE false 
    END
WHERE updated_at IS NULL OR retry_count IS NULL OR is_verified IS NULL;

-- Add RLS policies if they don't exist
DO $$
BEGIN
    -- Check if RLS is enabled, if not enable it
    IF NOT EXISTS (
        SELECT 1 FROM pg_tables 
        WHERE schemaname = 'public' 
        AND tablename = 'payments' 
        AND rowsecurity = true
    ) THEN
        ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
    END IF;
END $$;

-- Create policies for payment data access
-- Admin can do everything
DROP POLICY IF EXISTS "Allow admins to manage payments" ON public.payments;
CREATE POLICY "Allow admins to manage payments" 
    ON public.payments 
    FOR ALL
    TO authenticated
    USING (auth.uid() IN (
        SELECT id FROM public.users WHERE role = 'admin' OR role = 'super_admin'
    ))
    WITH CHECK (auth.uid() IN (
        SELECT id FROM public.users WHERE role = 'admin' OR role = 'super_admin'
    ));

-- Users can only see their own payments
DROP POLICY IF EXISTS "Users can view their own payments" ON public.payments;
CREATE POLICY "Users can view their own payments" 
    ON public.payments 
    FOR SELECT
    TO authenticated
    USING (user_id = auth.uid());

-- Users can create their own payments
DROP POLICY IF EXISTS "Users can create their own payments" ON public.payments;
CREATE POLICY "Users can create their own payments" 
    ON public.payments 
    FOR INSERT
    TO authenticated
    WITH CHECK (user_id = auth.uid());

-- Users can update their own payments (for retry scenarios)
DROP POLICY IF EXISTS "Users can update their own payments" ON public.payments;
CREATE POLICY "Users can update their own payments" 
    ON public.payments 
    FOR UPDATE
    TO authenticated
    USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

-- Add comments for documentation
COMMENT ON COLUMN public.payments.metadata IS 'JSONB field for storing Chapa/Telebirr response data and additional payment information';
COMMENT ON COLUMN public.payments.retry_count IS 'Number of retry attempts for failed payment operations';
COMMENT ON COLUMN public.payments.last_retry_at IS 'Timestamp of the last retry attempt';
COMMENT ON COLUMN public.payments.failure_reason IS 'Detailed reason for payment failure';
COMMENT ON COLUMN public.payments.is_verified IS 'Whether the payment has been verified with the payment provider';
COMMENT ON COLUMN public.payments.tele_birr_tx_ref IS 'Telebirr transaction reference number';