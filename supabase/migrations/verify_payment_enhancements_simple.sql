-- Simple Verification Script for Payment Enhancements Migration
-- This script verifies that all enhancements are properly implemented

-- ============================================================================
-- VERIFY PAYMENTS TABLE STRUCTURE
-- ============================================================================

SELECT 'Verifying payments table structure...' as status;

-- Check that all required columns exist in payments table
SELECT 
    'payments' as table_name,
    column_name, 
    data_type, 
    is_nullable, 
    column_default,
    CASE 
        WHEN column_name IN ('metadata', 'retry_count', 'last_retry_at', 'failure_reason', 'is_verified', 'updated_at', 'tele_birr_tx_ref') 
        THEN '✓ NEW COLUMN' 
        ELSE '' 
    END as enhancement_status
FROM information_schema.columns 
WHERE table_name = 'payments' AND table_schema = 'public'
ORDER BY ordinal_position;

-- ============================================================================
-- VERIFY RETRY_QUEUE TABLE STRUCTURE
-- ============================================================================

SELECT 'Verifying retry_queue table structure...' as status;

-- Check that retry_queue table exists with all required columns
SELECT 
    'retry_queue' as table_name,
    column_name, 
    data_type, 
    is_nullable, 
    column_default
FROM information_schema.columns 
WHERE table_name = 'retry_queue' AND table_schema = 'public'
ORDER BY ordinal_position;

-- ============================================================================
-- VERIFY REQUIRED COLUMNS EXIST
-- ============================================================================

SELECT 'Checking for required columns...' as status;

-- Check payments table required columns
SELECT 
    'payments' as table_name,
    CASE 
        WHEN EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'payments' AND column_name = 'metadata' AND table_schema = 'public')
        THEN '✓ metadata column exists'
        ELSE '✗ metadata column missing'
    END as metadata_check,
    CASE 
        WHEN EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'payments' AND column_name = 'retry_count' AND table_schema = 'public')
        THEN '✓ retry_count column exists'
        ELSE '✗ retry_count column missing'
    END as retry_count_check,
    CASE 
        WHEN EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'payments' AND column_name = 'last_retry_at' AND table_schema = 'public')
        THEN '✓ last_retry_at column exists'
        ELSE '✗ last_retry_at column missing'
    END as last_retry_at_check,
    CASE 
        WHEN EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'payments' AND column_name = 'failure_reason' AND table_schema = 'public')
        THEN '✓ failure_reason column exists'
        ELSE '✗ failure_reason column missing'
    END as failure_reason_check,
    CASE 
        WHEN EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'payments' AND column_name = 'is_verified' AND table_schema = 'public')
        THEN '✓ is_verified column exists'
        ELSE '✗ is_verified column missing'
    END as is_verified_check;

-- Check retry_queue table exists
SELECT 
    CASE 
        WHEN EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'retry_queue' AND table_schema = 'public')
        THEN '✓ retry_queue table exists'
        ELSE '✗ retry_queue table missing'
    END as retry_queue_table_check;

-- ============================================================================
-- VERIFY INDEXES
-- ============================================================================

SELECT 'Verifying indexes...' as status;

-- Check that required indexes exist
SELECT 
    tablename,
    indexname,
    CASE 
        WHEN indexname IN ('idx_payments_user_id', 'idx_payments_created_at') 
        THEN '✓ REQUIRED BY TASK' 
        ELSE '' 
    END as task_requirement
FROM pg_indexes 
WHERE tablename IN ('payments', 'retry_queue') 
AND schemaname = 'public'
AND indexname LIKE 'idx_%'
ORDER BY tablename, indexname;

-- Check specific required indexes
SELECT 
    CASE 
        WHEN EXISTS (SELECT 1 FROM pg_indexes WHERE indexname = 'idx_payments_user_id' AND schemaname = 'public')
        THEN '✓ idx_payments_user_id exists'
        ELSE '✗ idx_payments_user_id missing'
    END as user_id_index_check,
    CASE 
        WHEN EXISTS (SELECT 1 FROM pg_indexes WHERE indexname = 'idx_payments_created_at' AND schemaname = 'public')
        THEN '✓ idx_payments_created_at exists'
        ELSE '✗ idx_payments_created_at missing'
    END as created_at_index_check,
    CASE 
        WHEN EXISTS (SELECT 1 FROM pg_indexes WHERE indexname = 'idx_retry_queue_status' AND schemaname = 'public')
        THEN '✓ idx_retry_queue_status exists'
        ELSE '✗ idx_retry_queue_status missing'
    END as retry_queue_status_index_check;

-- ============================================================================
-- VERIFY CONSTRAINTS
-- ============================================================================

SELECT 'Verifying constraints...' as status;

-- Check that required constraints exist
SELECT 
    table_name,
    constraint_name,
    constraint_type
FROM information_schema.table_constraints
WHERE table_name IN ('payments', 'retry_queue')
AND table_schema = 'public'
AND constraint_type = 'CHECK'
ORDER BY table_name, constraint_name;

-- Check specific constraints
SELECT 
    CASE 
        WHEN EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_name = 'chk_payments_retry_count_positive' AND table_schema = 'public')
        THEN '✓ chk_payments_retry_count_positive exists'
        ELSE '✗ chk_payments_retry_count_positive missing'
    END as retry_count_constraint_check,
    CASE 
        WHEN EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_name = 'chk_payments_status_valid' AND table_schema = 'public')
        THEN '✓ chk_payments_status_valid exists'
        ELSE '✗ chk_payments_status_valid missing'
    END as status_constraint_check;

-- ============================================================================
-- VERIFY RLS POLICIES
-- ============================================================================

SELECT 'Verifying RLS policies...' as status;

-- Check that RLS is enabled
SELECT 
    tablename,
    CASE 
        WHEN rowsecurity = true THEN '✓ RLS enabled'
        ELSE '✗ RLS disabled'
    END as rls_status
FROM pg_tables 
WHERE schemaname = 'public' 
AND tablename IN ('payments', 'retry_queue');

-- ============================================================================
-- VERIFY TRIGGERS
-- ============================================================================

SELECT 'Verifying triggers...' as status;

-- Check that triggers exist
SELECT 
    event_object_table as table_name,
    trigger_name,
    '✓ Trigger exists' as status
FROM information_schema.triggers 
WHERE event_object_schema = 'public'
AND event_object_table IN ('payments', 'retry_queue')
ORDER BY event_object_table, trigger_name;

-- ============================================================================
-- SUMMARY
-- ============================================================================

SELECT 'VERIFICATION SUMMARY' as section;

-- Count of new columns in payments table
SELECT 
    'payments table enhancements' as category,
    COUNT(*) as new_columns_count
FROM information_schema.columns 
WHERE table_name = 'payments' 
AND table_schema = 'public'
AND column_name IN ('metadata', 'retry_count', 'last_retry_at', 'failure_reason', 'is_verified', 'updated_at', 'tele_birr_tx_ref');

-- Count of indexes
SELECT 
    'indexes created' as category,
    COUNT(*) as index_count
FROM pg_indexes 
WHERE tablename IN ('payments', 'retry_queue') 
AND schemaname = 'public'
AND indexname LIKE 'idx_%';

-- Count of constraints
SELECT 
    'constraints added' as category,
    COUNT(*) as constraint_count
FROM information_schema.table_constraints
WHERE table_name IN ('payments', 'retry_queue')
AND table_schema = 'public'
AND constraint_type = 'CHECK';

SELECT 'Payment enhancements verification completed!' as final_status;

-- ============================================================================
-- SAMPLE DATA TEST (Optional)
-- ============================================================================

-- Uncomment the following to test with sample data:

/*
-- Test inserting into enhanced payments table
INSERT INTO payments (
    user_id, 
    amount, 
    order_number, 
    status, 
    chapa_tx_ref, 
    created_at, 
    order_id, 
    payment_method, 
    metadata,
    retry_count,
    is_verified
) VALUES (
    auth.uid(),
    100.00,
    'TEST-' || extract(epoch from now())::text,
    'completed',
    'chapa_test_' || extract(epoch from now())::text,
    NOW(),
    gen_random_uuid(),
    'chapa',
    '{"provider": "chapa", "response_code": "success", "test": true}'::jsonb,
    0,
    true
) RETURNING id, metadata, retry_count, is_verified;

-- Test inserting into retry_queue
INSERT INTO retry_queue (
    operation_type, 
    payment_data, 
    error_message, 
    next_retry_at
) VALUES (
    'payment_persistence_test',
    '{"payment_id": "test", "amount": 100, "test": true}'::jsonb,
    'Test error message',
    NOW() + INTERVAL '5 minutes'
) RETURNING id, operation_type, status, next_retry_at;
*/