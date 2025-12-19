# Requirements Document

## Introduction

This feature adds a new admin tab that displays only paid orders with their associated custom logos, product details (size, color, quantity), and customer information. This enables administrators to efficiently view and manage orders that are ready for production/printing.

## Glossary

- **Admin_Panel**: The administrative interface accessible only to users with admin role
- **Paid_Order**: An order where `payment_status` equals 'completed'
- **Custom_Logo**: A user-uploaded image stored in the `custom_logos` table, linked to an order via `order_id`
- **Order_Item**: Individual product line items within an order, containing product details like size, color, and quantity
- **Logo_Position**: The x/y coordinates and dimensions specifying where the logo should be printed on the garment

## Requirements

### Requirement 1: Display Paid Orders Only

**User Story:** As an admin, I want to see only orders with completed payments, so that I can focus on orders ready for production.

#### Acceptance Criteria

1. WHEN the admin navigates to the Paid Orders tab, THE Admin_Panel SHALL display only orders where `payment_status` equals 'completed'
2. WHEN no paid orders exist, THE Admin_Panel SHALL display a message indicating no paid orders are available
3. THE Admin_Panel SHALL order paid orders by date in descending order (newest first)

### Requirement 2: Display Order Item Details

**User Story:** As an admin, I want to see the size, color, and quantity for each item in an order, so that I can prepare the correct products for printing.

#### Acceptance Criteria

1. WHEN displaying a paid order, THE Admin_Panel SHALL show each Order_Item's product name
2. WHEN displaying a paid order, THE Admin_Panel SHALL show each Order_Item's size
3. WHEN displaying a paid order, THE Admin_Panel SHALL show each Order_Item's color (as a color swatch and hex code)
4. WHEN displaying a paid order, THE Admin_Panel SHALL show each Order_Item's quantity
5. WHEN an order contains multiple items, THE Admin_Panel SHALL display all items in a list format

### Requirement 3: Display Custom Logo Information

**User Story:** As an admin, I want to see the custom logo attached to each order, so that I know what image to print on the clothes.

#### Acceptance Criteria

1. WHEN a paid order has an associated Custom_Logo, THE Admin_Panel SHALL display the logo image thumbnail
2. WHEN a paid order has an associated Custom_Logo, THE Admin_Panel SHALL display the Logo_Position (x, y coordinates)
3. WHEN a paid order has an associated Custom_Logo, THE Admin_Panel SHALL display the logo dimensions (width, height)
4. WHEN a paid order has no associated Custom_Logo, THE Admin_Panel SHALL display "No custom logo" indicator
5. WHEN the admin clicks on a logo thumbnail, THE Admin_Panel SHALL display a larger preview of the logo

### Requirement 4: Display Customer Information

**User Story:** As an admin, I want to see customer details for each order, so that I can contact them if needed.

#### Acceptance Criteria

1. WHEN displaying a paid order, THE Admin_Panel SHALL show the customer's full name
2. WHEN displaying a paid order, THE Admin_Panel SHALL show the customer's email
3. WHEN displaying a paid order, THE Admin_Panel SHALL show the shipping address
4. WHEN displaying a paid order, THE Admin_Panel SHALL show the order date

### Requirement 5: Admin Panel Tab Integration

**User Story:** As an admin, I want to access the paid orders view from the existing admin panel, so that I have a consistent navigation experience.

#### Acceptance Criteria

1. THE Admin_Panel SHALL include a new tab labeled "Paid Orders"
2. WHEN the admin clicks the "Paid Orders" tab, THE Admin_Panel SHALL navigate to the paid orders view
3. THE Admin_Panel SHALL maintain the existing tab structure and styling

### Requirement 6: Order Summary Display

**User Story:** As an admin, I want to see order totals and payment information, so that I can verify the financial details.

#### Acceptance Criteria

1. WHEN displaying a paid order, THE Admin_Panel SHALL show the total price
2. WHEN displaying a paid order, THE Admin_Panel SHALL show the payment method (Chapa or Telebirr)
3. WHEN displaying a paid order, THE Admin_Panel SHALL show the transaction reference
4. IF the order is a large order (>50 items), THEN THE Admin_Panel SHALL indicate the remaining balance if applicable
