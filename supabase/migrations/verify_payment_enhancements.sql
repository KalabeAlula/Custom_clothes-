-- Simple Verification Script for Payment Enhancements Migration
-- This script verifies that all enhancements are properly implemented

-- ============================================================================
-- VERIFY PAYMENTS TABLE STRUCTURE
-- ============================================================================

SELECT 'Verifying payments table structure...' as status;

-- Check that all required columns exist (simplified approach)
SELECT 
    CASE 
        WHEN COUNT(*) = 7 THEN 'All required columns exist in payments table ✓'
        ELSE 'Missing columns in payments table ✗ (found ' || COUNT(*) || ' of 7)'
    END as payments_columns_check
FROM information_schema.columns 
WHERE table_name = 'payments' 
AND table_schema = 'public'
AND column_name IN ('metadata', 'retry_count', 'last_retry_at', 'failure_reason', 'is_verified', 'updated_at', 'tele_birr_tx_ref');

-- ============================================================================
-- VERIFY RETRY_QUEUE TABLE STRUCTURE
-- ============================================================================

SELECT 'Verifying retry_queue table structure...' as status;

-- Check that retry_queue table exists
SELECT 
    CASE 
        WHEN EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'retry_queue' AND table_schema = 'public')
        THEN 'retry_queue table exists ✓'
        ELSE 'retry_queue table missing ✗'
    END as retry_queue_table_check;

-- Check retry_queue columns
SELECT 
    CASE 
        WHEN COUNT(*) = 11 THEN 'All retry_queue columns exist ✓'
        ELSE 'Missing retry_queue columns ✗ (found ' || COUNT(*) || ' of 11)'
    END as retry_queue_columns_check
FROM information_schema.columns 
WHERE table_name = 'retry_queue' 
AND table_schema = 'public'
AND column_name IN ('id', 'operation_type', 'payment_data', 'error_message', 'error_details', 'retry_count', 'max_retries', 'next_retry_at', 'status', 'created_at', 'updated_at');

-- ============================================================================
-- VERIFY INDEXES
-- ============================================================================

SELECT 'Verifying indexes...' as status;

-- Check specific required indexes
SELECT 
    CASE 
        WHEN EXISTS (SELECT 1 FROM pg_indexes WHERE indexname = 'idx_payments_user_id' AND schemaname = 'public')
        THEN 'idx_payments_user_id exists ✓'
        ELSE 'idx_payments_user_id missing ✗'
    END as user_id_index_check,
    CASE 
        WHEN EXISTS (SELECT 1 FROM pg_indexes WHERE indexname = 'idx_payments_created_at' AND schemaname = 'public')
        THEN 'idx_payments_created_at exists ✓'
        ELSE 'idx_payments_created_at missing ✗'
    END as created_at_index_check,
    CASE 
        WHEN EXISTS (SELECT 1 FROM pg_indexes WHERE indexname = 'idx_retry_queue_status' AND schemaname = 'public')
        THEN 'idx_retry_queue_status exists ✓'
        ELSE 'idx_retry_queue_status missing ✗'
    END as retry_queue_status_index_check;

-- ============================================================================
-- VERIFY CONSTRAINTS
-- ============================================================================

SELECT 'Verifying constraints...' as status;

-- Check specific constraints
SELECT 
    CASE 
        WHEN EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_name = 'chk_payments_retry_count_positive' AND table_schema = 'public')
        THEN 'chk_payments_retry_count_positive exists ✓'
        ELSE 'chk_payments_retry_count_positive missing ✗'
    END as retry_count_constraint_check,
    CASE 
        WHEN EXISTS (SELECT 1 FROM information_schema.table_constraints WHERE constraint_name = 'chk_payments_status_valid' AND table_schema = 'public')
        THEN 'chk_payments_status_valid exists ✓'
        ELSE 'chk_payments_status_valid missing ✗'
    END as status_constraint_check;

-- ============================================================================
-- VERIFY RLS POLICIES
-- ============================================================================

SELECT 'Verifying RLS policies...' as status;

-- Check that RLS is enabled
SELECT 
    tablename,
    CASE 
        WHEN rowsecurity = true THEN 'RLS enabled ✓'
        ELSE 'RLS disabled ✗'
    END as rls_status
FROM pg_tables 
WHERE schemaname = 'public' 
AND tablename IN ('payments', 'retry_queue');

-- ============================================================================
-- SUMMARY
-- ============================================================================

SELECT 'Payment enhancements verification completed!' as final_status;

-- Display table structures for manual verification
SELECT 'PAYMENTS TABLE STRUCTURE:' as info;
SELECT 
    column_name, 
    data_type, 
    is_nullable, 
    column_default,
    CASE WHEN column_name IN ('metadata', 'retry_count', 'last_retry_at', 'failure_reason', 'is_verified', 'updated_at', 'tele_birr_tx_ref') 
         THEN '← NEW' 
         ELSE '' 
    END as enhancement_status
FROM information_schema.columns 
WHERE table_name = 'payments' AND table_schema = 'public'
ORDER BY ordinal_position;

SELECT 'RETRY_QUEUE TABLE STRUCTURE:' as info;
SELECT 
    column_name, 
    data_type, 
    is_nullable, 
    column_default
FROM information_schema.columns 
WHERE table_name = 'retry_queue' AND table_schema = 'public'
ORDER BY ordinal_position;

SELECT 'INDEXES:' as info;
SELECT 
    tablename,
    indexname,
    CASE WHEN indexname LIKE '%user_id%' OR indexname LIKE '%created_at%' 
         THEN '← REQUIRED BY TASK' 
         ELSE '' 
    END as task_requirement
FROM pg_indexes 
WHERE tablename IN ('payments', 'retry_queue') 
AND schemaname = 'public'
ORDER BY tablename, indexname;