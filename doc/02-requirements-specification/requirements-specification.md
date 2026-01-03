# Software Requirements Specification Document

## Custom Ware Clothes E-Commerce Application

---

## Table of Contents

1. Introduction/Overview
2. Definitions, Acronyms, and Abbreviations
3. Current System Analysis
4. Proposed System
   - 4.1 Function Definition
   - 4.2 Functional Requirements
   - 4.3 Non-Functional Requirements
   - 4.4 System Models
5. User Interface
6. References
7. Annexes

---

## 1. Introduction/Overview

### 1.1 Purpose

This Software Requirements Specification (SRS) document provides a comprehensive description of the Custom Ware Clothes e-commerce application. It details the functional and non-functional requirements, system models, and user interface specifications for the proposed system.

### 1.2 Scope

Custom Ware Clothes is a multi-platform e-commerce application built using Flutter framework that enables users to:

- Browse and purchase clothing items
- Customize products with personal logos
- Manage orders and track deliveries
- Process payments through Ethiopian payment gateways (Chapa, Telebirr)

The system targets Web (primary), Android, iOS, and Desktop platforms (Windows, macOS, Linux).

### 1.3 Document Overview

This document is the second deliverable in the senior project documentation process, following the Project Proposal Document. It establishes the foundation for the Design Specification Document that follows.

---

## 2. Definitions, Acronyms, and Abbreviations

### 2.1 Definitions

| Term            | Definition                                                 |
| --------------- | ---------------------------------------------------------- |
| Product         | A clothing item available for purchase in the system       |
| Product Variant | A specific combination of size and color for a product     |
| Cart Item       | A product variant added to the shopping cart with quantity |
| Order           | A confirmed purchase containing one or more order items    |
| Custom Logo     | A user-uploaded image that can be applied to products      |
| Payment Gateway | Third-party service for processing online payments         |
| Admin           | System administrator with elevated privileges              |

### 2.2 Acronyms

| Acronym | Expansion                           |
| ------- | ----------------------------------- |
| SRS     | Software Requirements Specification |
| API     | Application Programming Interface   |
| UI      | User Interface                      |
| UX      | User Experience                     |
| CRUD    | Create, Read, Update, Delete        |
| OAuth   | Open Authorization                  |
| JWT     | JSON Web Token                      |
| ETB     | Ethiopian Birr (currency)           |
| UUID    | Universally Unique Identifier       |

### 2.3 Abbreviations

| Abbreviation | Meaning        |
| ------------ | -------------- |
| Auth         | Authentication |
| DB           | Database       |
| Tx           | Transaction    |
| Ref          | Reference      |
| Qty          | Quantity       |

---

## 3. Current System Analysis

### 3.1 Existing Scenario

Traditional clothing retail in Ethiopia faces several challenges:

1. **Limited Reach**: Physical stores are geographically constrained
2. **No Customization**: Standard products without personalization options
3. **Cash-Only Transactions**: Limited digital payment options
4. **Manual Inventory**: Paper-based stock management
5. **No Order Tracking**: Customers cannot track order status

### 3.2 Problems with Current System

| Problem                   | Impact                        |
| ------------------------- | ----------------------------- |
| Geographic limitations    | Reduced customer base         |
| No online presence        | Lost sales opportunities      |
| Manual processes          | Human errors, inefficiency    |
| Limited payment options   | Customer inconvenience        |
| No product customization  | Reduced customer satisfaction |
| Poor inventory visibility | Stock-outs or overstocking    |

---

## 4. Proposed System

### 4.1 Function Definition

The Custom Ware Clothes system provides the following core functions:

#### 4.1.1 Product Management Module

| Function             | Input                         | Process                          | Output                               |
| -------------------- | ----------------------------- | -------------------------------- | ------------------------------------ |
| Browse Products      | Category filter, search query | Query database, filter results   | Product list with images, prices     |
| View Product Details | Product ID                    | Fetch product data with variants | Product info, available sizes/colors |
| Filter by Category   | Category ID                   | Filter products by category      | Filtered product list                |

#### 4.1.2 Shopping Cart Module

| Function         | Input                      | Process                          | Output             |
| ---------------- | -------------------------- | -------------------------------- | ------------------ |
| Add to Cart      | Product variant, quantity  | Validate stock, create cart item | Updated cart       |
| Update Quantity  | Cart item ID, new quantity | Validate, update database        | Updated cart total |
| Remove from Cart | Cart item ID               | Delete cart item                 | Updated cart       |
| Calculate Total  | Cart items                 | Sum prices × quantities          | Total amount       |

#### 4.1.3 Order Management Module

| Function        | Input                     | Process                       | Output                    |
| --------------- | ------------------------- | ----------------------------- | ------------------------- |
| Create Order    | Cart items, shipping info | Validate, create order record | Order confirmation        |
| Process Payment | Order ID, payment method  | Initiate payment gateway      | Payment status            |
| Track Order     | Order ID                  | Fetch order status            | Order details, status     |
| Cancel Order    | Order ID                  | Validate, update status       | Cancellation confirmation |

#### 4.1.4 User Management Module

| Function       | Input                 | Process                   | Output          |
| -------------- | --------------------- | ------------------------- | --------------- |
| Register       | Email, password, name | Validate, create user     | User account    |
| Login          | Email, password       | Authenticate              | Session token   |
| OAuth Login    | Google credentials    | Verify with provider      | Session token   |
| Update Profile | User data             | Validate, update database | Updated profile |
| Reset Password | Email                 | Send reset link           | Confirmation    |

#### 4.1.5 Custom Logo Module

| Function         | Input                        | Process                   | Output             |
| ---------------- | ---------------------------- | ------------------------- | ------------------ |
| Upload Logo      | Image file                   | Validate, store in cloud  | Logo URL           |
| Position Logo    | X, Y coordinates, dimensions | Update logo metadata      | Positioned logo    |
| Apply to Product | Logo ID, Product ID          | Associate logo with order | Customized product |

#### 4.1.6 Admin Module

| Function          | Input                     | Process             | Output             |
| ----------------- | ------------------------- | ------------------- | ------------------ |
| Manage Products   | Product data              | CRUD operations     | Updated catalog    |
| Manage Orders     | Order ID, status          | Update order status | Order updated      |
| Manage Stock      | Product variant, quantity | Update inventory    | Stock updated      |
| View Transactions | Date range, filters       | Query payments      | Transaction report |

### 4.2 Functional Requirements

#### 4.2.1 User Authentication (FR-AUTH)

| ID         | Requirement                                                        |
| ---------- | ------------------------------------------------------------------ |
| FR-AUTH-01 | The system shall provide user registration with email and password |
| FR-AUTH-02 | The system shall provide user login with email and password        |
| FR-AUTH-03 | The system shall support Google OAuth sign-in                      |
| FR-AUTH-04 | The system shall provide password reset via email                  |
| FR-AUTH-05 | The system shall maintain user sessions with JWT tokens            |
| FR-AUTH-06 | The system shall provide secure logout functionality               |
| FR-AUTH-07 | The system shall validate email format during registration         |
| FR-AUTH-08 | The system shall enforce minimum password requirements             |

#### 4.2.2 Product Catalog (FR-PROD)

| ID         | Requirement                                                              |
| ---------- | ------------------------------------------------------------------------ |
| FR-PROD-01 | The system shall display all available products with images              |
| FR-PROD-02 | The system shall show product details including name, description, price |
| FR-PROD-03 | The system shall display available sizes for each product                |
| FR-PROD-04 | The system shall display available colors for each product               |
| FR-PROD-05 | The system shall filter products by category                             |
| FR-PROD-06 | The system shall show product stock availability                         |
| FR-PROD-07 | The system shall display product reviews and ratings                     |
| FR-PROD-08 | The system shall support product image zoom/preview                      |

#### 4.2.3 Shopping Cart (FR-CART)

| ID         | Requirement                                                          |
| ---------- | -------------------------------------------------------------------- |
| FR-CART-01 | The system shall allow adding products to cart with selected variant |
| FR-CART-02 | The system shall allow updating item quantities in cart              |
| FR-CART-03 | The system shall allow removing items from cart                      |
| FR-CART-04 | The system shall calculate and display cart total                    |
| FR-CART-05 | The system shall persist cart items for logged-in users              |
| FR-CART-06 | The system shall validate stock before adding to cart                |
| FR-CART-07 | The system shall display selected color and size for each item       |

#### 4.2.4 Order Management (FR-ORD)

| ID        | Requirement                                                                   |
| --------- | ----------------------------------------------------------------------------- |
| FR-ORD-01 | The system shall create orders from cart items                                |
| FR-ORD-02 | The system shall capture shipping address for orders                          |
| FR-ORD-03 | The system shall generate unique order reference numbers                      |
| FR-ORD-04 | The system shall track order status (pending, processing, shipped, delivered) |
| FR-ORD-05 | The system shall allow users to view order history                            |
| FR-ORD-06 | The system shall display order details including items and totals             |
| FR-ORD-07 | The system shall support large orders with partial payments                   |
| FR-ORD-08 | The system shall send order confirmation notifications                        |

#### 4.2.5 Payment Processing (FR-PAY)

| ID        | Requirement                                                  |
| --------- | ------------------------------------------------------------ |
| FR-PAY-01 | The system shall integrate with Chapa payment gateway        |
| FR-PAY-02 | The system shall integrate with Telebirr mobile money        |
| FR-PAY-03 | The system shall generate unique transaction references      |
| FR-PAY-04 | The system shall verify payment status with gateway          |
| FR-PAY-05 | The system shall update order status upon successful payment |
| FR-PAY-06 | The system shall handle payment failures gracefully          |
| FR-PAY-07 | The system shall implement payment retry mechanism           |
| FR-PAY-08 | The system shall maintain payment history records            |
| FR-PAY-09 | The system shall prevent duplicate payment processing        |
| FR-PAY-10 | The system shall display payment confirmation to users       |

#### 4.2.6 Custom Logo Feature (FR-LOGO)

| ID         | Requirement                                                |
| ---------- | ---------------------------------------------------------- |
| FR-LOGO-01 | The system shall allow users to upload custom logo images  |
| FR-LOGO-02 | The system shall validate logo file format (PNG, JPG)      |
| FR-LOGO-03 | The system shall store logos in cloud storage              |
| FR-LOGO-04 | The system shall allow positioning logo on product preview |
| FR-LOGO-05 | The system shall allow resizing logo dimensions            |
| FR-LOGO-06 | The system shall associate logos with orders               |
| FR-LOGO-07 | The system shall track logo payment status                 |
| FR-LOGO-08 | The system shall display logo preview on product           |

#### 4.2.7 User Profile (FR-PROF)

| ID         | Requirement                                       |
| ---------- | ------------------------------------------------- |
| FR-PROF-01 | The system shall display user profile information |
| FR-PROF-02 | The system shall allow updating full name         |
| FR-PROF-03 | The system shall allow updating phone number      |
| FR-PROF-04 | The system shall allow updating address           |
| FR-PROF-05 | The system shall allow changing password          |
| FR-PROF-06 | The system shall display user's order history     |
| FR-PROF-07 | The system shall display user's payment history   |

#### 4.2.8 Product Reviews (FR-REV)

| ID        | Requirement                                              |
| --------- | -------------------------------------------------------- |
| FR-REV-01 | The system shall allow users to submit product reviews   |
| FR-REV-02 | The system shall require rating (1-5 stars) with reviews |
| FR-REV-03 | The system shall display reviews on product pages        |
| FR-REV-04 | The system shall mark verified purchase reviews          |
| FR-REV-05 | The system shall allow helpful votes on reviews          |
| FR-REV-06 | The system shall display average product rating          |

#### 4.2.9 Admin Dashboard (FR-ADMIN)

| ID          | Requirement                                                 |
| ----------- | ----------------------------------------------------------- |
| FR-ADMIN-01 | The system shall provide admin login with role verification |
| FR-ADMIN-02 | The system shall allow adding new products                  |
| FR-ADMIN-03 | The system shall allow editing existing products            |
| FR-ADMIN-04 | The system shall allow deleting products                    |
| FR-ADMIN-05 | The system shall allow managing product categories          |
| FR-ADMIN-06 | The system shall display all orders with status             |
| FR-ADMIN-07 | The system shall allow updating order status                |
| FR-ADMIN-08 | The system shall display paid orders with logo information  |
| FR-ADMIN-09 | The system shall allow viewing customer logo uploads        |
| FR-ADMIN-10 | The system shall provide stock management interface         |
| FR-ADMIN-11 | The system shall display transaction history                |
| FR-ADMIN-12 | The system shall allow managing color mappings              |
| FR-ADMIN-13 | The system shall display order notifications                |

#### 4.2.10 Contact & Communication (FR-COMM)

| ID         | Requirement                                           |
| ---------- | ----------------------------------------------------- |
| FR-COMM-01 | The system shall provide contact form for inquiries   |
| FR-COMM-02 | The system shall send email notifications for orders  |
| FR-COMM-03 | The system shall send password reset emails           |
| FR-COMM-04 | The system shall store contact messages in database   |
| FR-COMM-05 | The system shall mark contact messages as read/unread |

---

### 4.3 Non-Functional Requirements

#### 4.3.1 Performance Requirements (NFR-PERF)

| ID          | Requirement                                                    |
| ----------- | -------------------------------------------------------------- |
| NFR-PERF-01 | The system shall load product pages within 3 seconds           |
| NFR-PERF-02 | The system shall handle concurrent users without degradation   |
| NFR-PERF-03 | The system shall cache frequently accessed data                |
| NFR-PERF-04 | The system shall optimize images for fast loading              |
| NFR-PERF-05 | The system shall maintain responsive UI during data operations |

#### 4.3.2 Security Requirements (NFR-SEC)

| ID         | Requirement                                          |
| ---------- | ---------------------------------------------------- |
| NFR-SEC-01 | The system shall encrypt user passwords              |
| NFR-SEC-02 | The system shall use HTTPS for all communications    |
| NFR-SEC-03 | The system shall implement Row Level Security (RLS)  |
| NFR-SEC-04 | The system shall validate all user inputs            |
| NFR-SEC-05 | The system shall protect against SQL injection       |
| NFR-SEC-06 | The system shall implement secure session management |
| NFR-SEC-07 | The system shall log security-related events         |

#### 4.3.3 Usability Requirements (NFR-USE)

| ID         | Requirement                                                     |
| ---------- | --------------------------------------------------------------- |
| NFR-USE-01 | The system shall provide responsive design for all screen sizes |
| NFR-USE-02 | The system shall support mobile navigation patterns             |
| NFR-USE-03 | The system shall provide clear error messages                   |
| NFR-USE-04 | The system shall maintain consistent UI design                  |
| NFR-USE-05 | The system shall provide loading indicators                     |
| NFR-USE-06 | The system shall support intuitive navigation                   |

#### 4.3.4 Reliability Requirements (NFR-REL)

| ID         | Requirement                                                 |
| ---------- | ----------------------------------------------------------- |
| NFR-REL-01 | The system shall implement payment retry queue for failures |
| NFR-REL-02 | The system shall handle network errors gracefully           |
| NFR-REL-03 | The system shall persist data to prevent loss               |
| NFR-REL-04 | The system shall provide error recovery mechanisms          |
| NFR-REL-05 | The system shall maintain data consistency                  |

#### 4.3.5 Scalability Requirements (NFR-SCALE)

| ID           | Requirement                                         |
| ------------ | --------------------------------------------------- |
| NFR-SCALE-01 | The system shall support growing product catalog    |
| NFR-SCALE-02 | The system shall handle increasing user base        |
| NFR-SCALE-03 | The system shall scale storage for images and logos |

#### 4.3.6 Compatibility Requirements (NFR-COMP)

| ID          | Requirement                                                          |
| ----------- | -------------------------------------------------------------------- |
| NFR-COMP-01 | The system shall run on Web browsers (Chrome, Firefox, Safari, Edge) |
| NFR-COMP-02 | The system shall run on Android devices (API 21+)                    |
| NFR-COMP-03 | The system shall run on iOS devices (iOS 11+)                        |
| NFR-COMP-04 | The system shall run on Windows desktop                              |
| NFR-COMP-05 | The system shall run on macOS desktop                                |
| NFR-COMP-06 | The system shall run on Linux desktop                                |

#### 4.3.7 Maintainability Requirements (NFR-MAINT)

| ID           | Requirement                                                   |
| ------------ | ------------------------------------------------------------- |
| NFR-MAINT-01 | The system shall follow modular architecture                  |
| NFR-MAINT-02 | The system shall use consistent coding standards              |
| NFR-MAINT-03 | The system shall implement comprehensive logging              |
| NFR-MAINT-04 | The system shall separate concerns (UI, business logic, data) |

---

### 4.4 System Models

#### 4.4.1 Use Case Diagram

```
                    ┌─────────────────────────────────────────────────────────┐
                    │              Custom Ware Clothes System                  │
                    │                                                          │
    ┌───────┐       │  ┌──────────────┐    ┌──────────────┐                   │
    │       │       │  │ Browse       │    │ View Product │                   │
    │       │───────┼─►│ Products     │───►│ Details      │                   │
    │       │       │  └──────────────┘    └──────────────┘                   │
    │       │       │                                                          │
    │       │       │  ┌──────────────┐    ┌──────────────┐                   │
    │ Guest │───────┼─►│ Register     │    │ Login        │                   │
    │       │       │  └──────────────┘    └──────────────┘                   │
    │       │       │                                                          │
    │       │       │  ┌──────────────┐                                       │
    │       │───────┼─►│ Contact Us   │                                       │
    └───────┘       │  └──────────────┘                                       │
                    │                                                          │
    ┌───────┐       │  ┌──────────────┐    ┌──────────────┐                   │
    │       │───────┼─►│ Add to Cart  │───►│ Checkout     │                   │
    │       │       │  └──────────────┘    └──────────────┘                   │
    │       │       │                           │                              │
    │       │       │  ┌──────────────┐         ▼                              │
    │       │───────┼─►│ Upload Logo  │    ┌──────────────┐                   │
    │ User  │       │  └──────────────┘    │ Make Payment │                   │
    │       │       │                      └──────────────┘                   │
    │       │       │  ┌──────────────┐    ┌──────────────┐                   │
    │       │───────┼─►│ View Orders  │    │ Write Review │                   │
    │       │       │  └──────────────┘    └──────────────┘                   │
    │       │       │                                                          │
    │       │       │  ┌──────────────┐                                       │
    │       │───────┼─►│ Manage       │                                       │
    └───────┘       │  │ Profile      │                                       │
                    │  └──────────────┘                                       │
                    │                                                          │
    ┌───────┐       │  ┌──────────────┐    ┌──────────────┐                   │
    │       │───────┼─►│ Manage       │    │ Manage       │                   │
    │       │       │  │ Products     │    │ Categories   │                   │
    │       │       │  └──────────────┘    └──────────────┘                   │
    │ Admin │       │                                                          │
    │       │       │  ┌──────────────┐    ┌──────────────┐                   │
    │       │───────┼─►│ Process      │    │ View         │                   │
    │       │       │  │ Orders       │    │ Transactions │                   │
    │       │       │  └──────────────┘    └──────────────┘                   │
    │       │       │                                                          │
    │       │       │  ┌──────────────┐                                       │
    │       │───────┼─►│ Manage       │                                       │
    └───────┘       │  │ Stock        │                                       │
                    │  └──────────────┘                                       │
                    └─────────────────────────────────────────────────────────┘
```

#### 4.4.2 Entity Relationship Diagram

```
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│     USERS       │       │    PRODUCTS     │       │   CATEGORIES    │
├─────────────────┤       ├─────────────────┤       ├─────────────────┤
│ id (PK, UUID)   │       │ id (PK, INT)    │       │ id (PK, BIGINT) │
│ fullname        │       │ name            │       │ name            │
│ email (UNIQUE)  │       │ description     │       └────────┬────────┘
│ phone (UNIQUE)  │       │ price           │                │
│ address         │       │ sizes           │                │
│ created_at      │       │ image_url       │                │
│ role            │       │ available_colors│       ┌────────┴────────┐
│ last_login      │       │ stock_quantity  │◄──────┤ category_id(FK) │
└────────┬────────┘       │ category_id(FK) │       └─────────────────┘
         │                │ created_at      │
         │                └────────┬────────┘
         │                         │
         │                         │
         │                ┌────────┴────────┐
         │                │ PRODUCT_VARIANTS│
         │                ├─────────────────┤
         │                │ id (PK, INT)    │
         │                │ product_id (FK) │
         │                │ color           │
         │                │ size            │
         │                │ stock_quantity  │
         │                │ created_at      │
         │                │ updated_at      │
         │                └────────┬────────┘
         │                         │
┌────────┴────────┐       ┌────────┴────────┐
│   CART_ITEMS    │       │                 │
├─────────────────┤       │                 │
│ id (PK, SERIAL) │       │                 │
│ user_id (FK)    │───────┤                 │
│ product_id (FK) │───────┤                 │
│ product_variant │───────┘                 │
│   _id (FK)      │                         │
│ quantity        │                         │
│ price           │                         │
└─────────────────┘                         │
                                            │
┌─────────────────┐       ┌─────────────────┤
│     ORDERS      │       │   ORDER_ITEMS   │
├─────────────────┤       ├─────────────────┤
│ id (PK, UUID)   │◄──────┤ order_id (FK)   │
│ user_id (FK)    │       │ id (PK, INT)    │
│ email           │       │ product_id (FK) │───────┘
│ full_name       │       │ product_variant │
│ shipping_address│       │   _id (FK)      │
│ total_price     │       │ name            │
│ status          │       │ price           │
│ payment_status  │       │ quantity        │
│ chapa_tx_ref    │       │ color           │
│ order_date      │       └─────────────────┘
│ is_large_order  │
│ remaining_balance│
│ total_items     │
│ updated_at      │
└────────┬────────┘
         │
         │
┌────────┴────────┐       ┌─────────────────┐
│    PAYMENTS     │       │   CUSTOM_LOGOS  │
├─────────────────┤       ├─────────────────┤
│ id (PK, INT)    │       │ id (PK, UUID)   │
│ user_id (FK)    │       │ user_id (FK)    │
│ order_id (FK)   │       │ order_id (FK)   │
│ amount          │       │ file_name       │
│ order_number    │       │ public_url      │
│ status          │       │ is_paid         │
│ chapa_tx_ref    │       │ created_at      │
│ tele_birr_tx_ref│       │ position_x      │
│ payment_method  │       │ position_y      │
│ created_at      │       │ width           │
│ updated_at      │       │ height          │
│ retry_count     │       └─────────────────┘
│ last_retry_at   │
│ failure_reason  │
│ is_verified     │
│ metadata        │
└─────────────────┘

┌─────────────────┐       ┌─────────────────┐
│    REVIEWS      │       │ CONTACT_MESSAGES│
├─────────────────┤       ├─────────────────┤
│ id (PK, UUID)   │       │ id (PK, UUID)   │
│ user_id (FK)    │       │ name            │
│ product_id (FK) │       │ email           │
│ rating          │       │ subject         │
│ review          │       │ message         │
│ created_at      │       │ created_at      │
│ is_verified_    │       │ is_read         │
│   purchase      │       └─────────────────┘
│ helpful_votes   │
└─────────────────┘

┌─────────────────┐       ┌─────────────────┐
│  RETRY_QUEUE    │       │ COLOR_MAPPINGS  │
├─────────────────┤       ├─────────────────┤
│ id (PK, UUID)   │       │ id (PK, BIGINT) │
│ operation_type  │       │ color_value     │
│ payment_data    │       │ color_name      │
│ error_message   │       │ created_at      │
│ error_details   │       │ updated_at      │
│ retry_count     │       └─────────────────┘
│ max_retries     │
│ next_retry_at   │
│ status          │
│ created_at      │
│ updated_at      │
└─────────────────┘
```

#### 4.4.3 Activity Diagram - Order Process

```
                    ┌─────────┐
                    │  Start  │
                    └────┬────┘
                         │
                         ▼
                ┌────────────────┐
                │ Browse Products│
                └────────┬───────┘
                         │
                         ▼
                ┌────────────────┐
                │ Select Product │
                └────────┬───────┘
                         │
                         ▼
                ┌────────────────┐
                │ Choose Variant │
                │ (Size, Color)  │
                └────────┬───────┘
                         │
                         ▼
              ┌──────────────────────┐
              │ Add Custom Logo?     │
              └──────────┬───────────┘
                         │
            ┌────────────┴────────────┐
            │ Yes                     │ No
            ▼                         │
    ┌───────────────┐                 │
    │ Upload Logo   │                 │
    └───────┬───────┘                 │
            │                         │
            ▼                         │
    ┌───────────────┐                 │
    │ Position Logo │                 │
    └───────┬───────┘                 │
            │                         │
            └────────────┬────────────┘
                         │
                         ▼
                ┌────────────────┐
                │ Add to Cart    │
                └────────┬───────┘
                         │
                         ▼
              ┌──────────────────────┐
              │ Continue Shopping?   │
              └──────────┬───────────┘
                         │
            ┌────────────┴────────────┐
            │ Yes                     │ No
            │                         │
            │                         ▼
            │                ┌────────────────┐
            │                │ View Cart      │
            │                └────────┬───────┘
            │                         │
            │                         ▼
            │                ┌────────────────┐
            │                │ Proceed to     │
            │                │ Checkout       │
            │                └────────┬───────┘
            │                         │
            │                         ▼
            │              ┌──────────────────────┐
            │              │ User Logged In?      │
            │              └──────────┬───────────┘
            │                         │
            │            ┌────────────┴────────────┐
            │            │ No                      │ Yes
            │            ▼                         │
            │    ┌───────────────┐                 │
            │    │ Login/Register│                 │
            │    └───────┬───────┘                 │
            │            │                         │
            │            └────────────┬────────────┘
            │                         │
            │                         ▼
            │                ┌────────────────┐
            │                │ Enter Shipping │
            │                │ Information    │
            │                └────────┬───────┘
            │                         │
            │                         ▼
            │                ┌────────────────┐
            │                │ Select Payment │
            │                │ Method         │
            │                └────────┬───────┘
            │                         │
            │            ┌────────────┴────────────┐
            │            │ Chapa        Telebirr   │
            │            ▼                         ▼
            │    ┌───────────────┐        ┌───────────────┐
            │    │ Redirect to   │        │ Redirect to   │
            │    │ Chapa Gateway │        │ Telebirr      │
            │    └───────┬───────┘        └───────┬───────┘
            │            │                         │
            │            └────────────┬────────────┘
            │                         │
            │                         ▼
            │              ┌──────────────────────┐
            │              │ Payment Successful?  │
            │              └──────────┬───────────┘
            │                         │
            │            ┌────────────┴────────────┐
            │            │ No                      │ Yes
            │            ▼                         ▼
            │    ┌───────────────┐        ┌───────────────┐
            │    │ Show Error    │        │ Create Order  │
            │    │ Retry Option  │        └───────┬───────┘
            │    └───────┬───────┘                │
            │            │                         ▼
            │            │                ┌───────────────┐
            │            │                │ Send Email    │
            │            │                │ Confirmation  │
            │            │                └───────┬───────┘
            │            │                         │
            │            │                         ▼
            │            │                ┌───────────────┐
            │            │                │ Show Success  │
            │            │                │ Page          │
            │            │                └───────┬───────┘
            │            │                         │
            └────────────┴─────────────────────────┘
                                   │
                                   ▼
                            ┌─────────┐
                            │   End   │
                            └─────────┘
```

#### 4.4.4 Sequence Diagram - User Authentication

```
┌──────┐          ┌──────────┐          ┌──────────┐          ┌──────────┐
│ User │          │    UI    │          │ Provider │          │ Supabase │
└──┬───┘          └────┬─────┘          └────┬─────┘          └────┬─────┘
   │                   │                     │                     │
   │ Enter Credentials │                     │                     │
   │──────────────────►│                     │                     │
   │                   │                     │                     │
   │                   │ Validate Input      │                     │
   │                   │─────────────────────│                     │
   │                   │                     │                     │
   │                   │ signIn(email, pass) │                     │
   │                   │────────────────────►│                     │
   │                   │                     │                     │
   │                   │                     │ auth.signInWithPassword()
   │                   │                     │────────────────────►│
   │                   │                     │                     │
   │                   │                     │    Session/Error    │
   │                   │                     │◄────────────────────│
   │                   │                     │                     │
   │                   │   Update State      │                     │
   │                   │◄────────────────────│                     │
   │                   │                     │                     │
   │  Show Result      │                     │                     │
   │◄──────────────────│                     │                     │
   │                   │                     │                     │
```

#### 4.4.5 Sequence Diagram - Payment Processing

```
┌──────┐     ┌──────────┐     ┌──────────┐     ┌───────────┐     ┌──────────┐
│ User │     │    UI    │     │ Provider │     │ChapaService│    │ Supabase │
└──┬───┘     └────┬─────┘     └────┬─────┘     └─────┬─────┘     └────┬─────┘
   │              │                │                 │                 │
   │ Click Pay    │                │                 │                 │
   │─────────────►│                │                 │                 │
   │              │                │                 │                 │
   │              │ initiatePayment│                 │                 │
   │              │───────────────►│                 │                 │
   │              │                │                 │                 │
   │              │                │ createOrder()   │                 │
   │              │                │────────────────────────────────────►
   │              │                │                 │                 │
   │              │                │    Order ID     │                 │
   │              │                │◄────────────────────────────────────
   │              │                │                 │                 │
   │              │                │ initializePayment()               │
   │              │                │────────────────►│                 │
   │              │                │                 │                 │
   │              │                │                 │ API Call to Chapa
   │              │                │                 │─────────────────►
   │              │                │                 │                 │
   │              │                │                 │ Checkout URL    │
   │              │                │◄────────────────│                 │
   │              │                │                 │                 │
   │              │ Redirect URL   │                 │                 │
   │              │◄───────────────│                 │                 │
   │              │                │                 │                 │
   │ Redirect to  │                │                 │                 │
   │ Payment Page │                │                 │                 │
   │◄─────────────│                │                 │                 │
   │              │                │                 │                 │
   │ Complete     │                │                 │                 │
   │ Payment      │                │                 │                 │
   │─────────────►│                │                 │                 │
   │              │                │                 │                 │
   │              │ verifyPayment  │                 │                 │
   │              │───────────────►│                 │                 │
   │              │                │                 │                 │
   │              │                │ verifyTransaction()               │
   │              │                │────────────────►│                 │
   │              │                │                 │                 │
   │              │                │   Status        │                 │
   │              │                │◄────────────────│                 │
   │              │                │                 │                 │
   │              │                │ updatePaymentStatus()             │
   │              │                │────────────────────────────────────►
   │              │                │                 │                 │
   │              │                │    Confirmed    │                 │
   │              │                │◄────────────────────────────────────
   │              │                │                 │                 │
   │              │ Success Page   │                 │                 │
   │              │◄───────────────│                 │                 │
   │              │                │                 │                 │
   │ Order        │                │                 │                 │
   │ Confirmation │                │                 │                 │
   │◄─────────────│                │                 │                 │
```

---

## 5. User Interface

### 5.1 Screen Overview

The application consists of the following main screens:

| Screen              | Description                                     | User Type |
| ------------------- | ----------------------------------------------- | --------- |
| Landing Page        | Home page with featured products and navigation | All       |
| Product Catalog     | Grid/list view of all products                  | All       |
| Product Details     | Detailed product view with variants             | All       |
| Login               | User authentication                             | Guest     |
| Register            | New user registration                           | Guest     |
| Forgot Password     | Password reset request                          | Guest     |
| Reset Password      | New password entry                              | Guest     |
| Shopping Cart       | Cart items and totals                           | User      |
| Checkout            | Shipping and payment                            | User      |
| Checkout Success    | Order confirmation                              | User      |
| Profile             | User information management                     | User      |
| Order History       | Past orders list                                | User      |
| Order Details       | Single order information                        | User      |
| Payment History     | Transaction records                             | User      |
| Review Page         | Product review submission                       | User      |
| Contact Page        | Contact form                                    | All       |
| About Page          | Company information                             | All       |
| Admin Dashboard     | Admin control panel                             | Admin     |
| Product Management  | CRUD for products                               | Admin     |
| Order Management    | Order processing                                | Admin     |
| Stock Management    | Inventory control                               | Admin     |
| Transaction History | Payment records                                 | Admin     |

### 5.2 Navigation Structure

```
┌─────────────────────────────────────────────────────────────────┐
│                        NAVIGATION BAR                            │
├─────────────────────────────────────────────────────────────────┤
│  Logo  │  Home  │  Products  │  About  │  Contact  │  Cart  │   │
│        │        │            │         │           │        │   │
│        │        │            │         │           │        │   │
│                                                    │ Profile │   │
│                                                    │ (if logged)│
└─────────────────────────────────────────────────────────────────┘

Mobile Navigation (Bottom Bar):
┌─────────────────────────────────────────────────────────────────┐
│                                                                  │
│    🏠        📦        🛒        👤        ☰                    │
│   Home    Products    Cart    Profile    Menu                   │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### 5.3 Key Screen Mockups

#### 5.3.1 Landing Page Layout

```
┌─────────────────────────────────────────────────────────────────┐
│                        NAVIGATION BAR                            │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │                                                            │  │
│  │                    HERO BANNER                             │  │
│  │              "Custom Ware Clothes"                         │  │
│  │           "Design Your Style"                              │  │
│  │                                                            │  │
│  │              [ Shop Now ]                                  │  │
│  │                                                            │  │
│  └───────────────────────────────────────────────────────────┘  │
│                                                                  │
│  ┌─────────────────── FEATURED PRODUCTS ────────────────────┐   │
│  │                                                           │   │
│  │  ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐     │   │
│  │  │  Image  │  │  Image  │  │  Image  │  │  Image  │     │   │
│  │  │         │  │         │  │         │  │         │     │   │
│  │  │ Product │  │ Product │  │ Product │  │ Product │     │   │
│  │  │  Name   │  │  Name   │  │  Name   │  │  Name   │     │   │
│  │  │  Price  │  │  Price  │  │  Price  │  │  Price  │     │   │
│  │  └─────────┘  └─────────┘  └─────────┘  └─────────┘     │   │
│  │                                                           │   │
│  └───────────────────────────────────────────────────────────┘   │
│                                                                  │
│  ┌─────────────────── CATEGORIES ───────────────────────────┐   │
│  │                                                           │   │
│  │    [ T-Shirts ]  [ Hoodies ]  [ Pants ]  [ Accessories ] │   │
│  │                                                           │   │
│  └───────────────────────────────────────────────────────────┘   │
│                                                                  │
├─────────────────────────────────────────────────────────────────┤
│                          FOOTER                                  │
└─────────────────────────────────────────────────────────────────┘
```

#### 5.3.2 Product Details Page Layout

```
┌─────────────────────────────────────────────────────────────────┐
│                        NAVIGATION BAR                            │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌─────────────────────┐  ┌─────────────────────────────────┐   │
│  │                     │  │                                  │   │
│  │                     │  │  Product Name                    │   │
│  │                     │  │  ─────────────                   │   │
│  │    PRODUCT IMAGE    │  │                                  │   │
│  │                     │  │  Price: ETB 1,500.00             │   │
│  │                     │  │                                  │   │
│  │                     │  │  Description:                    │   │
│  │                     │  │  Lorem ipsum dolor sit amet...   │   │
│  │                     │  │                                  │   │
│  └─────────────────────┘  │  Size:                           │   │
│                           │  [ S ] [ M ] [ L ] [ XL ]        │   │
│  ┌─────┐ ┌─────┐ ┌─────┐  │                                  │   │
│  │thumb│ │thumb│ │thumb│  │  Color:                          │   │
│  └─────┘ └─────┘ └─────┘  │  ● ● ● ● ●                       │   │
│                           │                                  │   │
│                           │  Quantity: [ - ] 1 [ + ]         │   │
│                           │                                  │   │
│                           │  [ Upload Custom Logo ]          │   │
│                           │                                  │   │
│                           │  [ ADD TO CART ]                 │   │
│                           │                                  │   │
│                           └─────────────────────────────────┘   │
│                                                                  │
│  ┌─────────────────── REVIEWS ──────────────────────────────┐   │
│  │  ★★★★☆ (4.2) - 24 Reviews                                │   │
│  │                                                           │   │
│  │  ┌─────────────────────────────────────────────────────┐ │   │
│  │  │ User Name          ★★★★★                            │ │   │
│  │  │ Great quality! Fits perfectly...                    │ │   │
│  │  │ Verified Purchase                                   │ │   │
│  │  └─────────────────────────────────────────────────────┘ │   │
│  │                                                           │   │
│  │  [ Write a Review ]                                      │   │
│  └───────────────────────────────────────────────────────────┘   │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

#### 5.3.3 Shopping Cart Layout

```
┌─────────────────────────────────────────────────────────────────┐
│                        NAVIGATION BAR                            │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  SHOPPING CART (3 items)                                        │
│  ═══════════════════════                                        │
│                                                                  │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │ ┌─────┐                                                    │  │
│  │ │Image│  Product Name                                      │  │
│  │ └─────┘  Size: M  |  Color: ●                             │  │
│  │          Price: ETB 1,500.00                               │  │
│  │          Qty: [ - ] 2 [ + ]        Total: ETB 3,000.00    │  │
│  │                                              [ Remove ]    │  │
│  └───────────────────────────────────────────────────────────┘  │
│                                                                  │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │ ┌─────┐                                                    │  │
│  │ │Image│  Product Name                                      │  │
│  │ └─────┘  Size: L  |  Color: ●                             │  │
│  │          Price: ETB 2,000.00                               │  │
│  │          Qty: [ - ] 1 [ + ]        Total: ETB 2,000.00    │  │
│  │          🎨 Custom Logo Applied                            │  │
│  │                                              [ Remove ]    │  │
│  └───────────────────────────────────────────────────────────┘  │
│                                                                  │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │                                                            │  │
│  │  Subtotal:                              ETB 5,000.00      │  │
│  │  Logo Customization:                    ETB   500.00      │  │
│  │  ─────────────────────────────────────────────────────    │  │
│  │  TOTAL:                                 ETB 5,500.00      │  │
│  │                                                            │  │
│  │              [ PROCEED TO CHECKOUT ]                       │  │
│  │                                                            │  │
│  └───────────────────────────────────────────────────────────┘  │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

#### 5.3.4 Checkout Page Layout

```
┌─────────────────────────────────────────────────────────────────┐
│                        NAVIGATION BAR                            │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  CHECKOUT                                                        │
│  ════════                                                        │
│                                                                  │
│  ┌─────────────────────────┐  ┌─────────────────────────────┐   │
│  │ SHIPPING INFORMATION    │  │ ORDER SUMMARY               │   │
│  │ ─────────────────────── │  │ ─────────────────────────── │   │
│  │                         │  │                              │   │
│  │ Full Name:              │  │ Product 1 (x2)    3,000.00  │   │
│  │ ┌─────────────────────┐ │  │ Product 2 (x1)    2,000.00  │   │
│  │ │                     │ │  │ Logo Fee            500.00  │   │
│  │ └─────────────────────┘ │  │ ─────────────────────────── │   │
│  │                         │  │ Total:          ETB 5,500.00│   │
│  │ Email:                  │  │                              │   │
│  │ ┌─────────────────────┐ │  └─────────────────────────────┘   │
│  │ │                     │ │                                    │
│  │ └─────────────────────┘ │                                    │
│  │                         │                                    │
│  │ Phone:                  │                                    │
│  │ ┌─────────────────────┐ │                                    │
│  │ │                     │ │                                    │
│  │ └─────────────────────┘ │                                    │
│  │                         │                                    │
│  │ Shipping Address:       │                                    │
│  │ ┌─────────────────────┐ │                                    │
│  │ │                     │ │                                    │
│  │ │                     │ │                                    │
│  │ └─────────────────────┘ │                                    │
│  │                         │                                    │
│  └─────────────────────────┘                                    │
│                                                                  │
│  PAYMENT METHOD                                                  │
│  ──────────────                                                  │
│                                                                  │
│  ┌─────────────────────┐  ┌─────────────────────┐               │
│  │                     │  │                     │               │
│  │   ○ CHAPA           │  │   ○ TELEBIRR        │               │
│  │   (Card/Mobile)     │  │   (Mobile Money)    │               │
│  │                     │  │                     │               │
│  └─────────────────────┘  └─────────────────────┘               │
│                                                                  │
│              [ PLACE ORDER - ETB 5,500.00 ]                     │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

#### 5.3.5 Admin Dashboard Layout

```
┌─────────────────────────────────────────────────────────────────┐
│  ADMIN DASHBOARD                              [ Logout ]         │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌─────────┐                                                    │
│  │ Products│  ┌─────────────────────────────────────────────┐   │
│  ├─────────┤  │                                              │   │
│  │ Orders  │  │  PRODUCTS MANAGEMENT                         │   │
│  ├─────────┤  │  ════════════════════                        │   │
│  │ Stock   │  │                                              │   │
│  ├─────────┤  │  [ + Add New Product ]                       │   │
│  │ Trans-  │  │                                              │   │
│  │ actions │  │  ┌────────────────────────────────────────┐  │   │
│  ├─────────┤  │  │ ID │ Name    │ Price  │ Stock │ Action │  │   │
│  │ Paid    │  │  ├────┼─────────┼────────┼───────┼────────┤  │   │
│  │ Orders  │  │  │ 1  │ T-Shirt │ 1,500  │  50   │ ✏️ 🗑️  │  │   │
│  ├─────────┤  │  │ 2  │ Hoodie  │ 2,500  │  30   │ ✏️ 🗑️  │  │   │
│  │ Colors  │  │  │ 3  │ Pants   │ 1,800  │  45   │ ✏️ 🗑️  │  │   │
│  └─────────┘  │  │ 4  │ Cap     │   500  │ 100   │ ✏️ 🗑️  │  │   │
│               │  └────────────────────────────────────────┘  │   │
│               │                                              │   │
│               │  Showing 1-4 of 4 products                   │   │
│               │                                              │   │
│               └─────────────────────────────────────────────┘   │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## 6. References

1. Flutter Documentation - https://docs.flutter.dev/
2. Dart Programming Language - https://dart.dev/guides
3. Supabase Documentation - https://supabase.com/docs
4. Riverpod State Management - https://riverpod.dev/
5. Chapa Payment Gateway API - https://developer.chapa.co/
6. Telebirr API Documentation - https://developer.ethiotelecom.et/
7. Google OAuth 2.0 - https://developers.google.com/identity/protocols/oauth2
8. Material Design Guidelines - https://material.io/design

---

## 7. Annexes

### Annex A: Data Collection Methods

The requirements for this system were gathered through:

1. **Literature Review**: Analysis of existing e-commerce platforms and best practices
2. **Market Research**: Study of Ethiopian e-commerce landscape and payment systems
3. **User Surveys**: Understanding customer needs for clothing customization
4. **Stakeholder Interviews**: Discussions with potential business owners

### Annex B: Technology Stack Summary

| Layer                | Technology                                          |
| -------------------- | --------------------------------------------------- |
| Frontend Framework   | Flutter 3.7.2+                                      |
| Programming Language | Dart                                                |
| State Management     | Riverpod                                            |
| Backend              | Supabase (PostgreSQL)                               |
| Authentication       | Supabase Auth + Google OAuth                        |
| File Storage         | Supabase Storage                                    |
| Payment Gateways     | Chapa, Telebirr                                     |
| Email Service        | Node.js + Nodemailer                                |
| Deployment           | Vercel (Web), Play Store (Android), App Store (iOS) |

### Annex C: Database Tables Summary

| Table            | Purpose                  | Key Fields                                |
| ---------------- | ------------------------ | ----------------------------------------- |
| users            | User accounts            | id, email, fullname, role                 |
| products         | Product catalog          | id, name, price, sizes, colors            |
| product_variants | Size/color combinations  | id, product_id, size, color, stock        |
| categories       | Product categories       | id, name                                  |
| cart_items       | Shopping cart            | id, user_id, product_variant_id, quantity |
| orders           | Customer orders          | id, user_id, total_price, status          |
| order_items      | Order line items         | id, order_id, product_id, quantity        |
| payments         | Payment records          | id, order_id, amount, status              |
| custom_logos     | Uploaded logos           | id, user_id, public_url, position         |
| reviews          | Product reviews          | id, user_id, product_id, rating           |
| contact_messages | Contact form submissions | id, name, email, message                  |
| retry_queue      | Failed payment retries   | id, payment_data, retry_count             |
| color_mappings   | Color name mappings      | id, color_value, color_name               |

### Annex D: User Roles and Permissions

| Role  | Permissions                                                    |
| ----- | -------------------------------------------------------------- |
| Guest | Browse products, view details, contact form                    |
| User  | All Guest + Cart, Checkout, Orders, Profile, Reviews           |
| Admin | All User + Product CRUD, Order management, Stock, Transactions |

---

_Document Version: 1.0_
_Last Updated: December 2025_
_Project: Custom Ware Clothes E-Commerce Application_
