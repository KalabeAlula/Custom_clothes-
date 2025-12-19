# Implementation Plan: Admin Paid Orders with Logos

## Overview

This implementation adds a new "Paid Orders" tab to the admin panel that displays only orders with completed payments, including their custom logos, order item details (size, color, quantity), and customer information.

## Tasks

- [x] 1. Create the PaidOrderWithLogo data model

  - Create `lib/model/paid_order_with_logo.dart`
  - Combine Order and CustomLogo into a single model
  - Add helper methods for logo position/dimension display
  - Add `hasLogo`, `totalItems`, `isLargeOrder` getters
  - _Requirements: 3.1, 3.2, 3.3, 3.4, 6.4_

- [x] 2. Create the paid orders provider

  - [x] 2.1 Add `paidOrdersWithLogosProvider` to `lib/Provider/order_providers.dart`

    - Fetch all orders and filter by `payment_status = 'completed'`
    - Sort by date descending (newest first)
    - Fetch associated logo for each order using `getLogoForOrder`
    - Return list of `PaidOrderWithLogo` objects
    - _Requirements: 1.1, 1.3, 3.1_

  - [x] 2.2 Write property test for paid orders filter correctness

    - **Property 1: Paid Orders Filter Correctness**
    - **Validates: Requirements 1.1**

  - [x] 2.3 Write property test for chronological ordering
    - **Property 2: Chronological Ordering**
    - **Validates: Requirements 1.3**

- [x] 3. Create the PaidOrderCard widget

  - [x] 3.1 Create `lib/Web/Screens/admin/paid_order_card.dart`

    - Customer info section (name, email, shipping address, order date)
    - Order items list with product name, size, color swatch, quantity
    - Logo preview section with thumbnail, position, dimensions
    - Payment summary section (total, method, tx ref, remaining balance)
    - _Requirements: 2.1-2.5, 3.1-3.4, 4.1-4.4, 6.1-6.4_

  - [x] 3.2 Write property test for order item display completeness

    - **Property 3: Order Item Display Completeness**
    - **Validates: Requirements 2.1, 2.2, 2.3, 2.4, 2.5**

  - [x] 3.3 Write property test for customer information display completeness
    - **Property 6: Customer Information Display Completeness**
    - **Validates: Requirements 4.1, 4.2, 4.3, 4.4**

- [x] 4. Create the LogoPreviewDialog widget

  - Create `lib/Web/Screens/admin/logo_preview_dialog.dart`
  - Display full-size logo image in a modal dialog
  - Show logo position and dimension details
  - Handle image loading errors with placeholder
  - _Requirements: 3.5_

- [x] 5. Create the PaidOrdersTab widget

  - [x] 5.1 Create `lib/Web/Screens/admin/paid_orders_tab.dart`

    - Use `paidOrdersWithLogosProvider` to fetch data
    - Display list of PaidOrderCard widgets
    - Show empty state message when no paid orders
    - Show loading indicator while fetching
    - Show error state with retry button on failure
    - _Requirements: 1.2, 5.1_

  - [x] 5.2 Write property test for logo information display completeness

    - **Property 4: Logo Information Display Completeness**
    - **Validates: Requirements 3.1, 3.2, 3.3**

  - [x] 5.3 Write property test for no logo indicator
    - **Property 5: No Logo Indicator**
    - **Validates: Requirements 3.4**

- [x] 6. Integrate into Admin Panel

  - [x] 6.1 Update `lib/Web/Screens/admin/admin_page.dart`
    - Add "Paid Orders" tab to TabBar (increase tab count from 5 to 6)
    - Add PaidOrdersTab to TabBarView
    - Import the new paid_orders_tab.dart
    - _Requirements: 5.1, 5.2, 5.3_

- [x] 7. Checkpoint - Ensure all tests pass

  - Ensure all tests pass, ask the user if questions arise.

- [x] 8. Add payment information display

  - [x] 8.1 Enhance PaidOrderCard with payment details

    - Display payment method (Chapa/Telebirr)
    - Display transaction reference
    - Display remaining balance for large orders (>50 items)
    - _Requirements: 6.1, 6.2, 6.3, 6.4_

  - [x] 8.2 Write property test for payment information display completeness

    - **Property 7: Payment Information Display Completeness**
    - **Validates: Requirements 6.1, 6.2, 6.3**

  - [x] 8.3 Write property test for large order balance display
    - **Property 8: Large Order Balance Display**
    - **Validates: Requirements 6.4**

- [ ] 9. Final checkpoint - Ensure all tests pass
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- All tasks are required for comprehensive implementation
- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation
- Property tests validate universal correctness properties
- Unit tests validate specific examples and edge cases
