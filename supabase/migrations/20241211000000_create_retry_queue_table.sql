-- Create retry_queue table for failed payment operations
CREATE TABLE IF NOT EXISTS retry_queue (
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

-- Create indexes for efficient querying
CREATE INDEX IF NOT EXISTS idx_retry_queue_status ON retry_queue(status);
CREATE INDEX IF NOT EXISTS idx_retry_queue_next_retry ON retry_queue(next_retry_at) WHERE status = 'pending';
CREATE INDEX IF NOT EXISTS idx_retry_queue_operation_type ON retry_queue(operation_type);
CREATE INDEX IF NOT EXISTS idx_retry_queue_created_at ON retry_queue(created_at);

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_retry_queue_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to automatically update updated_at
CREATE TRIGGER trigger_retry_queue_updated_at
    BEFORE UPDATE ON retry_queue
    FOR EACH ROW
    EXECUTE FUNCTION update_retry_queue_updated_at();

-- Add RLS (Row Level Security) policies if needed
ALTER TABLE retry_queue ENABLE ROW LEVEL SECURITY;

-- Allow service role to manage retry queue
CREATE POLICY "Service role can manage retry queue" ON retry_queue
    FOR ALL USING (auth.role() = 'service_role');

-- Allow authenticated users to view their own retry entries (optional)
CREATE POLICY "Users can view own retry entries" ON retry_queue
    FOR SELECT USING (
        auth.uid()::text = (payment_data->>'userId')::text
    );

-- Add comment for documentation
COMMENT ON TABLE retry_queue IS 'Queue for retrying failed payment operations with exponential backoff';
COMMENT ON COLUMN retry_queue.operation_type IS 'Type of operation (e.g., payment_persistence)';
COMMENT ON COLUMN retry_queue.payment_data IS 'JSON data containing payment information for retry';
COMMENT ON COLUMN retry_queue.error_message IS 'Human-readable error message';
COMMENT ON COLUMN retry_queue.error_details IS 'Detailed error information including stack traces';
COMMENT ON COLUMN retry_queue.retry_count IS 'Current number of retry attempts';
COMMENT ON COLUMN retry_queue.max_retries IS 'Maximum number of retry attempts before moving to dead letter queue';
COMMENT ON COLUMN retry_queue.next_retry_at IS 'Timestamp when next retry should be attempted';
COMMENT ON COLUMN retry_queue.status IS 'Current status: pending, processing, completed, or failed';