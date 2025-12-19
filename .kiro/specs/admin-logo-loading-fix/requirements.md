# Requirements Document

## Introduction

This feature addresses the issue where custom logos are not loading correctly in the admin paid orders view. The root cause is that logo finalization after payment may fail silently, leaving logos with invalid URLs or missing `order_id` associations.

## Glossary

- **Custom_Logo**: A user-uploaded image stored in the `custom_logos` table, linked to an order via `order_id`
- **Logo_Finalization**: The process of moving a logo from temporary storage to permanent storage after payment confirmation
- **Public_URL**: The publicly accessible URL for the logo image stored in Supabase storage
- **Temp_Bucket**: The `temp-logos` storage bucket for logos during checkout
- **Final_Bucket**: The `custom-uploads` storage bucket for finalized logos after payment

## Requirements

### Requirement 1: Logo Finalization Reliability

**User Story:** As a system, I want logo finalization to be reliable and recoverable, so that custom logos are always accessible after payment.

#### Acceptance Criteria

1. WHEN logo finalization fails during checkout, THE System SHALL log the error with sufficient detail for debugging
2. WHEN logo storage transfer fails, THE System SHALL attempt to use the existing temporary URL as a fallback
3. WHEN logo database update fails, THE System SHALL retry the operation before marking as failed
4. THE System SHALL validate that the `public_url` is accessible before marking finalization as complete

### Requirement 2: Logo URL Validation

**User Story:** As an admin, I want to see valid logo images in paid orders, so that I can prepare orders for production.

#### Acceptance Criteria

1. WHEN displaying a logo in admin panel, THE System SHALL verify the URL is valid before attempting to load
2. IF the logo URL is invalid or inaccessible, THEN THE System SHALL display a clear error indicator
3. WHEN a logo URL points to the temp bucket, THE System SHALL attempt to locate the logo in the final bucket

### Requirement 3: Logo-Order Association Integrity

**User Story:** As a system, I want logos to be correctly associated with their orders, so that admins can see the right logo for each order.

#### Acceptance Criteria

1. WHEN finalizing a logo, THE System SHALL ensure the `order_id` is correctly set in the database
2. WHEN querying logos for an order, THE System SHALL handle cases where `order_id` is null or mismatched
3. THE System SHALL provide a mechanism to manually associate orphaned logos with their orders

### Requirement 4: Diagnostic Logging

**User Story:** As a developer, I want detailed logging for logo operations, so that I can diagnose issues quickly.

#### Acceptance Criteria

1. WHEN logo finalization starts, THE System SHALL log the logo ID, user ID, and order ID
2. WHEN logo storage operations occur, THE System SHALL log the source and destination paths
3. WHEN logo finalization completes or fails, THE System SHALL log the final status and any error details
4. THE System SHALL use structured logging that can be filtered by operation type
