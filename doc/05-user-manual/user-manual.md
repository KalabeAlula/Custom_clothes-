# User Manual

## Custom Ware Clothes E-Commerce Application

---

## Table of Contents

1. [Installation Guide](#1-installation-guide)
2. [Getting Started](#2-getting-started)
3. [User Interface Overview](#3-user-interface-overview)
4. [Feature Guides](#4-feature-guides)
   - 4.1 Customer Features
   - 4.2 Admin Features
5. [Error Handling and Reporting](#5-error-handling-and-reporting)
6. [Help and Support](#6-help-and-support)
7. [Troubleshooting](#7-troubleshooting)

---

## 1. Installation Guide

### 1.1 System Requirements

#### 1.1.1 For End Users (Web Application)

| Component           | Minimum Requirement                           |
| ------------------- | --------------------------------------------- |
| Web Browser         | Chrome 90+, Firefox 88+, Safari 14+, Edge 90+ |
| Internet Connection | Stable connection (1 Mbps minimum)            |
| Screen Resolution   | 1024x768 or higher                            |
| JavaScript          | Enabled                                       |
| Cookies             | Enabled                                       |

#### 1.1.2 For Mobile Application (Android/iOS)

| Platform | Minimum Version                      |
| -------- | ------------------------------------ |
| Android  | Android 5.0 (API Level 21) or higher |
| iOS      | iOS 11.0 or higher                   |

#### 1.1.3 For Developers

| Component   | Requirement                               |
| ----------- | ----------------------------------------- |
| Flutter SDK | Version 3.7.2 or higher                   |
| Dart SDK    | Version 3.7.2 or higher                   |
| IDE         | Android Studio, VS Code, or IntelliJ IDEA |
| Git         | For version control                       |

### 1.2 Web Application Access

The web application is deployed and accessible at:

```
https://customwareclothes.com
```

**Steps to Access:**

1. Open your preferred web browser
2. Navigate to `https://customwareclothes.com`
3. The application will load automatically
4. No installation required

### 1.3 Mobile Application Installation

#### 1.3.1 Android Installation

**From APK File:**

1. Download the `custom_ware_clothes.apk` file
2. Enable "Install from Unknown Sources" in Settings > Security
3. Tap the downloaded APK file
4. Follow the installation prompts
5. Open the application from your app drawer

**From Google Play Store (when available):**

1. Open Google Play Store
2. Search for "Custom Ware Clothes"
3. Tap "Install"
4. Wait for download and installation to complete
5. Tap "Open" to launch the application

#### 1.3.2 iOS Installation

**From App Store (when available):**

1. Open the App Store
2. Search for "Custom Ware Clothes"
3. Tap "Get" then "Install"
4. Authenticate with Face ID, Touch ID, or Apple ID password
5. Wait for download and installation
6. Tap "Open" to launch the application

### 1.4 Development Environment Setup

#### 1.4.1 Prerequisites

1. **Install Flutter SDK:**

   ```bash
   # Download Flutter from https://docs.flutter.dev/get-started/install
   # Extract to desired location
   # Add to PATH environment variable
   ```

2. **Verify Installation:**

   ```bash
   flutter doctor
   ```

3. **Install IDE Extensions:**
   - VS Code: Install "Flutter" and "Dart" extensions
   - Android Studio: Flutter plugin

#### 1.4.2 Project Setup

1. **Clone the Repository:**

   ```bash
   git clone <repository-url>
   cd custom_ware_clothes
   ```

2. **Install Dependencies:**

   ```bash
   flutter pub get
   ```

3. **Configure Environment:**
   - Copy `lib/config.dart.example` to `lib/config.dart`
   - Update configuration values (Supabase, Chapa, etc.)

4. **Run the Application:**

   ```bash
   # For web
   flutter run -d chrome

   # For Android
   flutter run

   # For iOS (macOS only)
   flutter run -d ios
   ```

### 1.5 Backend Services Setup

#### 1.5.1 Supabase Configuration

1. Create a Supabase account at https://supabase.com
2. Create a new project
3. Note the Project URL and Anon Key
4. Update `lib/config.dart` with your credentials

#### 1.5.2 Payment Gateway Setup (Chapa)

1. Register at https://chapa.co
2. Obtain your secret key
3. Configure webhook URLs
4. Update `lib/config.dart` with Chapa credentials

#### 1.5.3 Email Service Setup

1. Configure SMTP settings in `lib/config.dart`
2. Or deploy the Node.js email server:
   ```bash
   cd email-server
   npm install
   npm start
   ```

---

## 2. Getting Started

### 2.1 First-Time User Registration

#### 2.1.1 Creating an Account

1. Navigate to the application homepage
2. Click on "Sign Up" or "Register" button
3. Fill in the registration form:
   - **Full Name**: Enter your complete name
   - **Email Address**: Provide a valid email address
   - **Password**: Create a strong password (minimum 8 characters)
   - **Confirm Password**: Re-enter your password
4. Click "Create Account"
5. Check your email for verification link
6. Click the verification link to activate your account

#### 2.1.2 Google Sign-Up (Alternative)

1. On the registration page, click "Sign up with Google"
2. Select your Google account
3. Grant necessary permissions
4. Your account will be created automatically

### 2.2 Logging In

#### 2.2.1 Email/Password Login

1. Click "Login" on the homepage
2. Enter your registered email address
3. Enter your password
4. Click "Sign In"
5. You will be redirected to the dashboard

#### 2.2.2 Google Sign-In

1. Click "Sign in with Google"
2. Select your Google account
3. You will be logged in automatically

#### 2.2.3 Remember Me

- Check "Remember Me" to stay logged in on this device
- Uncheck for public/shared computers

### 2.3 Password Recovery

If you forget your password:

1. Click "Forgot Password?" on the login page
2. Enter your registered email address
3. Click "Send Reset Link"
4. Check your email for the reset link
5. Click the link and enter your new password
6. Confirm the new password
7. Click "Reset Password"
8. Log in with your new password

### 2.4 Account Verification

- New accounts require email verification
- Check your spam/junk folder if you don't see the email
- Verification links expire after 24 hours
- Request a new link if needed

### 2.5 User Roles

The system supports two user roles:

| Role         | Description                                    | Access Level                                                                  |
| ------------ | ---------------------------------------------- | ----------------------------------------------------------------------------- |
| **Customer** | Regular users who browse and purchase products | Browse products, manage cart, place orders, view order history                |
| **Admin**    | System administrators                          | All customer features + product management, order processing, user management |

---

## 3. User Interface Overview

### 3.1 Navigation Structure

#### 3.1.1 Main Navigation (Web)

```
┌─────────────────────────────────────────────────────────────┐
│  [Logo]    Home   Products   About   Contact    [Cart] [Profile] │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│                      Main Content Area                       │
│                                                             │
├─────────────────────────────────────────────────────────────┤
│                        Footer                               │
└─────────────────────────────────────────────────────────────┘
```

**Navigation Items:**

- **Home**: Landing page with featured products and promotions
- **Products**: Browse all available products
- **About**: Company information and story
- **Contact**: Contact form and support information
- **Cart**: Shopping cart summary
- **Profile**: User account management

#### 3.1.2 Mobile Navigation

On mobile devices, navigation is accessed through:

- Bottom navigation bar (main sections)
- Hamburger menu (additional options)
- Swipe gestures for certain actions

### 3.2 Homepage Layout

#### 3.2.1 Sections

1. **Hero Section**: Featured banner with call-to-action
2. **Featured Products**: Highlighted product cards
3. **Categories**: Product category quick links
4. **Promotions**: Current deals and offers
5. **About Preview**: Brief company introduction
6. **Footer**: Links, contact info, social media

#### 3.2.2 Quick Actions

- **Search Bar**: Find products quickly
- **Category Filters**: Narrow down product browsing
- **Sort Options**: Sort by price, popularity, newest

### 3.3 Product Pages

#### 3.3.1 Product Listing Page

- **Grid/List View**: Toggle between display modes
- **Filters Sidebar**: Filter by category, price, size, color
- **Pagination**: Navigate through product pages
- **Product Cards**: Image, name, price, quick add to cart

#### 3.3.2 Product Detail Page

- **Product Images**: Gallery with zoom functionality
- **Product Information**:
  - Name and description
  - Price
  - Available sizes
  - Available colors
  - Stock status
- **Customization Options**:
  - Logo upload
  - Color selection
  - Size selection
- **Action Buttons**:
  - Add to Cart
  - Buy Now
  - Add to Wishlist
- **Reviews Section**: Customer reviews and ratings

### 3.4 Shopping Cart

#### 3.4.1 Cart Layout

- **Item List**: Product image, name, variant, quantity, price
- **Quantity Controls**: Increase/decrease item quantity
- **Remove Button**: Remove items from cart
- **Cart Summary**:
  - Subtotal
  - Shipping estimate
  - Tax (if applicable)
  - Total
- **Checkout Button**: Proceed to checkout

#### 3.4.2 Cart Features

- **Save for Later**: Move items to wishlist
- **Apply Coupon**: Enter promotional codes
- **Continue Shopping**: Return to product browsing

### 3.5 Checkout Process

#### 3.5.1 Checkout Steps

1. **Shipping Information**
   - Full name
   - Phone number
   - Delivery address
   - Special instructions

2. **Order Review**
   - Item summary
   - Shipping details
   - Total cost

3. **Payment**
   - Select payment method (Chapa, Telebirr)
   - Complete payment

4. **Confirmation**
   - Order number
   - Estimated delivery
   - Email confirmation

### 3.6 User Dashboard

#### 3.6.1 Dashboard Sections

- **Profile Information**: View and edit personal details
- **Order History**: List of past orders with status
- **Saved Addresses**: Manage delivery addresses
- **Payment Methods**: Saved payment options
- **Account Settings**: Password change, notifications

#### 3.6.2 Order Status Indicators

| Status     | Description                         | Color  |
| ---------- | ----------------------------------- | ------ |
| Pending    | Order received, awaiting processing | Yellow |
| Processing | Order being prepared                | Blue   |
| Shipped    | Order dispatched                    | Purple |
| Delivered  | Order completed                     | Green  |
| Cancelled  | Order cancelled                     | Red    |

### 3.7 Admin Dashboard

#### 3.7.1 Admin Navigation

- **Dashboard**: Overview statistics
- **Products**: Manage product catalog
- **Orders**: Process and track orders
- **Categories**: Manage product categories
- **Users**: User management
- **Reports**: Sales and analytics

#### 3.7.2 Admin Features

- Real-time order notifications
- Stock management
- Transaction monitoring
- Customer communication tools

---

## 4. Feature Guides

### 4.1 Customer Features

#### 4.1.1 Browsing Products

**How to Browse Products:**

1. Click "Products" in the main navigation
2. Use the search bar to find specific items
3. Apply filters to narrow results:
   - Category
   - Price range
   - Size
   - Color
4. Sort results by:
   - Price (Low to High / High to Low)
   - Newest arrivals
   - Popularity
5. Click on any product to view details

**Tips:**

- Use multiple filters for precise results
- Save favorite filters for quick access
- Check stock availability indicator

#### 4.1.2 Product Customization

**Adding a Custom Logo:**

1. Navigate to a customizable product
2. Click "Customize" or "Add Logo"
3. Click "Upload Logo" button
4. Select an image from your device:
   - Supported formats: PNG, JPG, JPEG
   - Recommended size: 500x500 pixels minimum
   - Maximum file size: 5MB
5. Position the logo on the product preview
6. Adjust size and placement
7. Click "Apply" to save customization

**Selecting Product Variants:**

1. On the product page, select:
   - **Size**: Choose from available sizes (S, M, L, XL, etc.)
   - **Color**: Pick your preferred color
2. Check the live preview for your selection
3. Verify stock availability for your combination

#### 4.1.3 Managing the Shopping Cart

**Adding Items to Cart:**

1. On any product page, select desired options
2. Enter quantity (default is 1)
3. Click "Add to Cart"
4. A confirmation message will appear
5. Continue shopping or proceed to checkout

**Viewing Cart:**

1. Click the cart icon in the navigation
2. Review all items
3. Modify quantities using +/- buttons
4. Remove items by clicking the trash icon
5. See updated totals automatically

**Saving Items for Later:**

1. In the cart, click "Save for Later" on any item
2. Items move to your wishlist
3. Access wishlist from your profile

#### 4.1.4 Checkout Process

**Step-by-Step Checkout:**

1. **Review Cart**
   - Verify all items and quantities
   - Apply any coupon codes
   - Click "Proceed to Checkout"

2. **Enter Shipping Details**
   - Fill in full name
   - Enter phone number
   - Provide complete address:
     - Street address
     - City
     - Region/State
     - Postal code (if applicable)
   - Add delivery instructions (optional)

3. **Review Order**
   - Confirm shipping details
   - Verify item list
   - Check total amount
   - Click "Continue to Payment"

4. **Make Payment**
   - Select payment method:
     - **Chapa**: Credit/Debit card, bank transfer
     - **Telebirr**: Mobile money
   - Follow payment provider instructions
   - Wait for confirmation

5. **Order Confirmation**
   - Save your order number
   - Check email for confirmation
   - Track order in your dashboard

#### 4.1.5 Order Management

**Viewing Order History:**

1. Go to your profile/dashboard
2. Click "My Orders"
3. See list of all orders with:
   - Order number
   - Date placed
   - Total amount
   - Current status
4. Click any order for detailed information

**Tracking an Order:**

1. In order details, view current status
2. Check estimated delivery date
3. View shipping updates (if available)
4. Contact support for assistance

**Cancelling an Order:**

1. Open order details
2. Click "Cancel Order" (only available for pending orders)
3. Select cancellation reason
4. Confirm cancellation
5. Refund will be processed to original payment method

#### 4.1.6 Managing Profile

**Updating Profile Information:**

1. Click on your profile icon
2. Select "Edit Profile"
3. Update information:
   - Profile picture
   - Full name
   - Phone number
   - Email address
4. Click "Save Changes"

**Changing Password:**

1. Go to Account Settings
2. Click "Change Password"
3. Enter current password
4. Enter new password
5. Confirm new password
6. Click "Update Password"

**Managing Addresses:**

1. Go to "Saved Addresses"
2. **Add New Address**:
   - Click "Add Address"
   - Fill in address details
   - Set as default (optional)
   - Save
3. **Edit Address**:
   - Click edit icon on existing address
   - Modify details
   - Save changes
4. **Delete Address**:
   - Click delete icon
   - Confirm deletion

#### 4.1.7 Writing Reviews

**How to Write a Review:**

1. Go to "My Orders"
2. Find delivered order
3. Click "Write Review" on eligible products
4. Rate the product (1-5 stars)
5. Write your review:
   - Title (optional)
   - Detailed feedback
   - Upload photos (optional)
6. Click "Submit Review"

**Review Guidelines:**

- Be honest and constructive
- Focus on product quality and experience
- Avoid inappropriate language
- Reviews may take 24-48 hours to appear

### 4.2 Admin Features

#### 4.2.1 Accessing Admin Dashboard

1. Log in with admin credentials
2. Click on profile menu
3. Select "Admin Dashboard"
4. Overview page displays key metrics

#### 4.2.2 Product Management

**Adding a New Product:**

1. Navigate to "Products" tab
2. Click "Add New Product"
3. Fill in product details:
   - **Basic Info**:
     - Product name
     - Description
     - Category
     - Base price
   - **Images**:
     - Upload product images
     - Set primary image
     - Add additional views
   - **Variants**:
     - Add available sizes
     - Add available colors
     - Set stock quantity for each variant
     - Set variant-specific prices (if different)
   - **Customization**:
     - Enable/disable logo customization
     - Set customization options
4. Click "Save Product"

**Editing a Product:**

1. Find product in product list
2. Click "Edit" button
3. Modify desired fields
4. Update images if needed
5. Adjust stock quantities
6. Click "Save Changes"

**Managing Stock:**

1. Go to "Stock Management" tab
2. View current inventory levels
3. **Update Stock**:
   - Click on product
   - Enter new quantity
   - Set low stock threshold
   - Save
4. **Stock Alerts**:
   - View items below threshold
   - Receive notifications for low stock

**Deleting a Product:**

1. Locate product in list
2. Click "Delete" button
3. Confirm deletion
4. Product will be removed from storefront

#### 4.2.3 Order Management

**Viewing Orders:**

1. Go to "Orders" tab
2. See list of all orders
3. Filter by status:
   - Pending
   - Processing
   - Shipped
   - Delivered
   - Cancelled
4. Sort by date, amount, or status

**Processing Orders:**

1. Click on order to view details
2. Review order information:
   - Customer details
   - Items ordered
   - Shipping address
   - Payment status
3. Update order status:
   - **Pending → Processing**: Click "Process Order"
   - **Processing → Shipped**: Click "Mark as Shipped"
     - Enter tracking number (optional)
     - Select shipping provider
   - **Shipped → Delivered**: Click "Mark as Delivered"
4. Add internal notes if needed

**Handling Order Issues:**

1. View order details
2. Click "Contact Customer" to send message
3. For cancellations:
   - Review cancellation request
   - Approve or deny
   - Process refund if approved

**Order Notifications:**

- Real-time notifications for new orders
- Browser notifications (if enabled)
- Sound alerts for urgent orders
- Notification panel in dashboard

#### 4.2.4 Category Management

**Adding a Category:**

1. Go to "Categories" tab
2. Click "Add Category"
3. Enter category details:
   - Name
   - Description
   - Parent category (if subcategory)
   - Upload category image
4. Click "Save Category"

**Editing Categories:**

1. Find category in list
2. Click "Edit"
3. Modify details
4. Save changes

**Organizing Categories:**

- Drag and drop to reorder
- Set category hierarchy
- Enable/disable categories
- View product count per category

#### 4.2.5 Color Management

**Managing Colors:**

1. Navigate to "Color Management" tab
2. View all available colors
3. **Add Color**:
   - Click "Add Color"
   - Enter color name
   - Select color code
   - Upload color swatch image
   - Save
4. **Edit Color**:
   - Click edit on existing color
   - Update details
   - Save
5. **Delete Color**:
   - Click delete
   - Confirm (note: cannot delete if used by products)

#### 4.2.6 Transaction Monitoring

**Viewing Transactions:**

1. Go to "Transactions" tab
2. See list of all payments
3. Filter by:
   - Date range
   - Payment method
   - Status
4. Export data to CSV

**Transaction Details:**

- Transaction ID
- Order reference
- Customer name
- Amount
- Payment method
- Status
- Timestamp

**Handling Failed Payments:**

1. View failed transactions
2. Check error details
3. Contact customer if needed
4. Retry or refund as appropriate

#### 4.2.7 User Management

**Viewing Users:**

1. Navigate to "Users" tab
2. See list of registered users
3. Search by name or email
4. Filter by role, registration date

**Managing User Accounts:**

1. Click on user to view details
2. **Actions Available**:
   - View order history
   - Edit user information
   - Change user role
   - Disable/enable account
   - Reset password
   - Delete account

**Admin Privileges:**

- Promote user to admin
- Demote admin to customer
- View admin activity logs

#### 4.2.8 Reports and Analytics

**Available Reports:**

1. **Sales Report**
   - Daily/weekly/monthly sales
   - Revenue trends
   - Top selling products

2. **Inventory Report**
   - Stock levels
   - Low stock alerts
   - Product movement

3. **Customer Report**
   - New registrations
   - Active users
   - Customer retention

**Generating Reports:**

1. Select report type
2. Set date range
3. Apply filters
4. Click "Generate"
5. Export as PDF or Excel

---

## 5. Error Handling and Reporting

### 5.1 Common Error Messages

#### 5.1.1 Authentication Errors

| Error Message               | Cause                 | Solution                                              |
| --------------------------- | --------------------- | ----------------------------------------------------- |
| "Invalid email or password" | Incorrect credentials | Check email/password, use password reset if forgotten |
| "Account not verified"      | Email not verified    | Check email for verification link                     |
| "Account disabled"          | Account suspended     | Contact support                                       |
| "Session expired"           | Login timeout         | Log in again                                          |

#### 5.1.2 Payment Errors

| Error Message            | Cause                            | Solution                                            |
| ------------------------ | -------------------------------- | --------------------------------------------------- |
| "Payment failed"         | Insufficient funds, bank decline | Check account balance, try different payment method |
| "Payment timeout"        | Network issue during payment     | Retry payment, check internet connection            |
| "Invalid card details"   | Incorrect card information       | Verify card number, expiry, CVV                     |
| "Currency not supported" | Card doesn't support ETB         | Use different card or payment method                |

#### 5.1.3 Product/Order Errors

| Error Message         | Cause                    | Solution                                |
| --------------------- | ------------------------ | --------------------------------------- |
| "Out of stock"        | Item no longer available | Check similar products or contact admin |
| "Invalid quantity"    | Quantity exceeds stock   | Reduce quantity to available amount     |
| "Order not found"     | Incorrect order number   | Check order number, contact support     |
| "Cannot cancel order" | Order already processed  | Contact support for assistance          |

### 5.2 Error Reporting

#### 5.2.1 Automatic Error Reporting

The application automatically reports:

- Application crashes
- Unexpected errors
- Performance issues
- Network failures

#### 5.2.2 Manual Error Reporting

**How to Report an Issue:**

1. Go to "Contact" page
2. Select "Report a Problem" as subject
3. Provide details:
   - What you were trying to do
   - What happened instead
   - Error message (if any)
   - Screenshots (if possible)
4. Include device/browser information
5. Submit the report

#### 5.2.3 Contacting Support

**Support Channels:**

- **Email**: support@customwareclothes.com
- **Contact Form**: Available on Contact page
- **Phone**: +251-XXX-XXXXXX (business hours)

**Information to Provide:**

- User ID or email
- Timestamp of issue
- Screenshots
- Steps to reproduce
- Browser/device info

---

## 6. Help and Support

### 6.1 Frequently Asked Questions (FAQ)

#### 6.1.1 Account Questions

**Q: How do I change my email address?**
A: Go to Profile > Edit Profile > Update Email. You'll need to verify the new email address.

**Q: Can I have multiple shipping addresses?**
A: Yes, you can save multiple addresses in your profile and select one during checkout.

**Q: How do I delete my account?**
A: Contact support to request account deletion. Note that order history will be retained for legal purposes.

#### 6.1.2 Order Questions

**Q: How long does delivery take?**
A: Standard delivery is 3-5 business days within Addis Ababa, 5-7 days for other regions.

**Q: Can I modify my order after placing it?**
A: Orders can only be modified if status is "Pending". Contact support immediately for assistance.

**Q: What is your return policy?**
A: We accept returns within 7 days of delivery for unworn items with original tags.

#### 6.1.3 Payment Questions

**Q: What payment methods are accepted?**
A: We accept Chapa (cards, bank transfer) and Telebirr mobile money.

**Q: Is my payment information secure?**
A: Yes, we use industry-standard encryption. We never store your card details.

**Q: How do I get a refund?**
A: Refunds are processed to the original payment method within 5-10 business days.

#### 6.1.4 Product Questions

**Q: What file formats are supported for logo upload?**
A: PNG, JPG, and JPEG formats are supported. Maximum file size is 5MB.

**Q: Can I see a preview of my customized product?**
A: Yes, the product page shows a live preview of your customization.

**Q: What if my size is out of stock?**
A: You can request a restock notification, or contact us for availability.

### 6.2 Support Hours

| Channel      | Availability         | Response Time    |
| ------------ | -------------------- | ---------------- |
| Email        | 24/7                 | Within 24 hours  |
| Contact Form | 24/7                 | Within 24 hours  |
| Phone        | Mon-Fri, 9AM-6PM EAT | Immediate        |
| Live Chat    | Mon-Fri, 9AM-6PM EAT | Within 5 minutes |

### 6.3 Self-Help Resources

- **Video Tutorials**: Available on our YouTube channel
- **Blog**: Tips, trends, and how-to guides
- **Community Forum**: User discussions and Q&A

---

## 7. Troubleshooting

### 7.1 Application Won't Load

**Symptoms:**

- Blank page
- Loading spinner never stops
- Error message on load

**Solutions:**

1. **Check Internet Connection**
   - Verify you're connected to the internet
   - Try loading other websites
   - Restart your router if needed

2. **Clear Browser Cache**
   - Press Ctrl+Shift+R (Windows) or Cmd+Shift+R (Mac)
   - Or clear cache from browser settings
   - Restart browser

3. **Try Different Browser**
   - Use Chrome, Firefox, Safari, or Edge
   - Ensure browser is updated to latest version

4. **Disable Browser Extensions**
   - Ad blockers may interfere
   - Try incognito/private mode

### 7.2 Login Issues

**Problem: Can't Log In**

1. **Verify Credentials**
   - Check Caps Lock is off
   - Try typing password in visible field first
   - Ensure correct email format

2. **Reset Password**
   - Use "Forgot Password" link
   - Check spam folder for reset email
   - Use reset link within 24 hours

3. **Account Verification**
   - Check if email is verified
   - Look for verification email
   - Request new verification link

**Problem: Session Keeps Expiring**

1. Check "Remember Me" option
2. Disable browser's "Clear cookies on exit"
3. Check system date/time is correct

### 7.3 Payment Issues

**Problem: Payment Keeps Failing**

1. **Verify Card Details**
   - Check card number, expiry, CVV
   - Ensure card is enabled for online transactions
   - Verify sufficient balance

2. **Try Alternative Method**
   - Use different card
   - Try Telebirr instead of Chapa
   - Contact your bank

3. **Network Issues**
   - Ensure stable internet connection
   - Don't refresh page during payment
   - Wait for confirmation before closing

**Problem: Payment Successful but Order Not Created**

1. Don't place order again
2. Check email for order confirmation
3. Check order history in profile
4. Contact support with payment reference

### 7.4 Product/Order Issues

**Problem: Can't Add Item to Cart**

1. Check if size/color is selected
2. Verify item is in stock
3. Try refreshing the page
4. Clear browser cache

**Problem: Order Status Not Updating**

1. Refresh the order page
2. Check email for updates
3. Allow 24 hours for status changes
4. Contact support if stuck for more than 48 hours

### 7.5 Image/Logo Upload Issues

**Problem: Logo Won't Upload**

1. **Check File Format**
   - Ensure PNG, JPG, or JPEG
   - Convert file if needed

2. **Check File Size**
   - Maximum 5MB
   - Compress image if too large

3. **Check Image Dimensions**
   - Minimum 500x500 pixels recommended
   - Square images work best

4. **Browser Issues**
   - Try different browser
   - Disable image compression extensions

### 7.6 Mobile App Issues

**Problem: App Crashes**

1. **Force Close and Restart**
   - Close app completely
   - Reopen from app drawer

2. **Clear App Data**
   - Android: Settings > Apps > Custom Ware Clothes > Clear Cache
   - iOS: Uninstall and reinstall

3. **Update App**
   - Check for updates in app store
   - Install latest version

**Problem: Notifications Not Working**

1. Check notification permissions in settings
2. Ensure Do Not Disturb is off
3. Check app notification settings
4. Reinstall app if issue persists

### 7.7 Performance Issues

**Problem: Slow Loading**

1. **Check Internet Speed**
   - Minimum 1 Mbps recommended
   - Use speed test to verify

2. **Close Other Tabs/Apps**
   - Free up system resources
   - Close unnecessary applications

3. **Update Browser/App**
   - Use latest version
   - Enable hardware acceleration

**Problem: Images Not Loading**

1. Check internet connection
2. Disable image blockers
3. Try different network
4. Clear cache and reload

### 7.8 Contact Support

If issues persist after trying above solutions:

1. **Gather Information:**
   - Screenshot of error
   - Steps taken before error
   - Browser/device information
   - Time when issue occurred

2. **Contact Methods:**
   - Email: support@customwareclothes.com
   - Contact form on website
   - Phone during business hours

3. **Expected Response:**
   - Acknowledgment within 2 hours
   - Resolution or update within 24 hours
   - Escalation to technical team if needed

---

## Document Information

| Property            | Value                    |
| ------------------- | ------------------------ |
| Document Version    | 1.0                      |
| Last Updated        | January 2026             |
| Application Version | 1.0.0+1                  |
| Author              | Custom Ware Clothes Team |

---

**End of User Manual**
