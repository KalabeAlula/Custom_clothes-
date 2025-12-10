# Custom Ware Clothes - Flutter E-commerce Application

## Project Overview

Custom Ware Clothes is a Flutter-based e-commerce application that allows users to browse, customize, and purchase clothing items. The application uses Supabase as its backend service and implements a modern, responsive design.

## Project Structure

### Core Components

#### 1. Main Application (`lib/main.dart`)

- Entry point of the application
- Initializes Supabase connection
- Sets up the main MaterialApp with routing

#### 2. Configuration (`lib/config.dart`)

- Contains application-wide configuration settings
- Supabase configuration parameters

### Directory Structure

```
lib/
├── Core/           # Core functionality and utilities
├── Web/           # Web-specific features and components
│   ├── features/
│   │   ├── admin/     # Admin dashboard and management
│   │   ├── products/  # Product listing and details
│   │   ├── auth/      # Authentication features
│   │   └── Landing/   # Landing page components
├── model/         # Data models
├── Provider/      # State management
├── widgets/       # Reusable UI components
├── data/          # Data handling and services
└── View/          # View components
```

### Key Features

#### 1. Product Management

- Product listing and details
- Customizable product cards
- Product variants handling
- Image management with Supabase storage

#### 2. User Features

- Authentication
- Shopping cart
- Order management
- User profiles

#### 3. Admin Features

- Product management
- Order processing
- User management

### Data Models

#### 1. Product Related

- `Product`: Core product information
- `ProductVariant`: Product variations (size, color)
- `CartItem`: Shopping cart items
- `OrderItem`: Order line items

#### 2. User Related

- `User`: User profile and information
- `Order`: Order details and status
- `Payment`: Payment information
- `Review`: Product reviews

### UI Components

#### 1. Product Cards

- `ProductCardCustomizable`: Customizable product display
- Supports multiple colors and sizes
- Quantity selection
- Price display

#### 2. Authentication

- Login/Register forms
- Google Sign-In integration
- Password recovery
- Session management

### State Management

- Uses Riverpod for state management
- Providers for various features
- Centralized state handling

### Backend Integration

- Supabase for backend services
- Real-time database updates
- File storage for product images
- Authentication services (Email/Password + Google OAuth)

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Supabase account and credentials

### Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Configure Supabase credentials in `lib/config.dart`
4. Set up Google Sign-In (see [GOOGLE_SIGNIN_SETUP.md](GOOGLE_SIGNIN_SETUP.md))
5. Run the application:
   ```bash
   flutter run
   ```

### Environment Setup

Ensure you have the following environment variables set:

- Supabase URL
- Supabase Anonymous Key

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.
