# System Design Document (SDD)

## Custom Ware Clothes E-Commerce Application

---

## Table of Contents

1. Introduction/Overview
2. Design Goals
3. Software Architecture
4. Subsystem Decomposition
5. Hardware/Software Mapping
6. Data Persistence Management
7. Access Control and Security
8. References
9. Annexes

---

## 1. Introduction/Overview

### 1.1 Purpose

This System Design Document (SDD) describes the high-level architecture and design decisions for the Custom Ware Clothes e-commerce application. It builds upon the Requirements Specification Document and provides the foundation for the Object Design Document.

### 1.2 Scope

This document covers:

- Overall system architecture
- Subsystem decomposition and interactions
- Technology stack decisions
- Data persistence strategies
- Security and access control mechanisms

### 1.3 References

- Requirements Specification Document (doc/02-requirements-specification/)
- Flutter Documentation (https://docs.flutter.dev/)
- Supabase Documentation (https://supabase.com/docs)
- Riverpod Documentation (https://riverpod.dev/)

---

## 2. Design Goals

### 2.1 Primary Design Goals

| Goal               | Description                                | Priority |
| ------------------ | ------------------------------------------ | -------- |
| Cross-Platform     | Single codebase for Web, Mobile, Desktop   | High     |
| Responsive UI      | Adaptive layouts for all screen sizes      | High     |
| Offline Resilience | Graceful handling of network issues        | Medium   |
| Scalability        | Support growing user base and catalog      | Medium   |
| Maintainability    | Clean architecture, separation of concerns | High     |
| Performance        | Fast load times, smooth animations         | High     |

### 2.2 Design Trade-offs

| Trade-off                | Decision                 | Rationale                                   |
| ------------------------ | ------------------------ | ------------------------------------------- |
| Build vs Buy (Backend)   | Buy (Supabase)           | Faster development, managed infrastructure  |
| Build vs Buy (Payments)  | Buy (Chapa, Telebirr)    | Local payment gateway expertise, compliance |
| Native vs Cross-Platform | Cross-Platform (Flutter) | Single codebase, faster iteration           |
| REST vs GraphQL          | REST (Supabase)          | Simpler integration, auto-generated APIs    |
| Local vs Cloud Storage   | Cloud (Supabase Storage) | Centralized, accessible across devices      |

### 2.3 Design Constraints

1. **Ethiopian Payment Gateways**: Must integrate with Chapa and Telebirr
2. **Multi-Platform Support**: Must run on Web, Android, iOS, Desktop
3. **Real-time Updates**: Order status and inventory must sync in real-time
4. **Image-Heavy Content**: Product images require optimization
5. **Offline Capability**: Basic browsing should work offline

---

## 3. Software Architecture

### 3.1 Architectural Pattern

The system follows a **Layered Architecture** with **Provider Pattern** for state management:

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         PRESENTATION LAYER                               │
│  ┌─────────────────────────────────────────────────────────────────┐    │
│  │                        Screens (Pages)                           │    │
│  │  Landing │ Products │ Cart │ Checkout │ Profile │ Admin │ Auth  │    │
│  └─────────────────────────────────────────────────────────────────┘    │
│  ┌─────────────────────────────────────────────────────────────────┐    │
│  │                     Widgets (Components)                         │    │
│  │  ProductCard │ CartItem │ NavBar │ Forms │ Buttons │ Dialogs    │    │
│  └─────────────────────────────────────────────────────────────────┘    │
├─────────────────────────────────────────────────────────────────────────┤
│                      STATE MANAGEMENT LAYER                              │
│  ┌─────────────────────────────────────────────────────────────────┐    │
│  │                    Riverpod Providers                            │    │
│  │  AuthProvider │ CartProvider │ ProductProvider │ OrderProvider   │    │
│  │  PaymentProvider │ UserProvider │ ReviewProvider │ LogoProvider  │    │
│  └─────────────────────────────────────────────────────────────────┘    │
├─────────────────────────────────────────────────────────────────────────┤
│                        BUSINESS LOGIC LAYER                              │
│  ┌─────────────────────────────────────────────────────────────────┐    │
│  │                      Core Services                               │    │
│  │  ChapaService │ TelebirrService │ OrderProcessor │ LogoService   │    │
│  │  PaymentVerificationService │ CheckoutService │ EmailService     │    │
│  └─────────────────────────────────────────────────────────────────┘    │
│  ┌─────────────────────────────────────────────────────────────────┐    │
│  │                      View Models                                 │    │
│  │  ProductView │ CartView │ OrderView │ UserView │ PaymentView     │    │
│  └─────────────────────────────────────────────────────────────────┘    │
├─────────────────────────────────────────────────────────────────────────┤
│                          DATA LAYER                                      │
│  ┌─────────────────────────────────────────────────────────────────┐    │
│  │                       Data Models                                │    │
│  │  Product │ User │ Order │ CartItem │ Payment │ Review │ Logo    │    │
│  └─────────────────────────────────────────────────────────────────┘    │
├─────────────────────────────────────────────────────────────────────────┤
│                       EXTERNAL SERVICES                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐                   │
│  │   Supabase   │  │    Chapa     │  │   Telebirr   │                   │
│  │  (Database,  │  │  (Payment    │  │  (Mobile     │                   │
│  │   Auth,      │  │   Gateway)   │  │   Money)     │                   │
│  │   Storage)   │  │              │  │              │                   │
│  └──────────────┘  └──────────────┘  └──────────────┘                   │
│  ┌──────────────┐  ┌──────────────┐                                     │
│  │   Node.js    │  │   Google     │                                     │
│  │   Server     │  │   OAuth      │                                     │
│  │  (Email)     │  │              │                                     │
│  └──────────────┘  └──────────────┘                                     │
└─────────────────────────────────────────────────────────────────────────┘
```

### 3.2 Component Diagram

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        Flutter Application                               │
│                                                                          │
│  ┌────────────────────────────────────────────────────────────────────┐ │
│  │                         main.dart                                   │ │
│  │  - App initialization                                               │ │
│  │  - Supabase setup                                                   │ │
│  │  - Provider scope                                                   │ │
│  │  - Route configuration                                              │ │
│  └────────────────────────────────────────────────────────────────────┘ │
│                              │                                           │
│              ┌───────────────┼───────────────┐                          │
│              ▼               ▼               ▼                          │
│  ┌──────────────────┐ ┌──────────────┐ ┌──────────────────┐            │
│  │   Web Screens    │ │Mobile Screens│ │  Shared Widgets  │            │
│  │  ─────────────── │ │ ──────────── │ │  ─────────────── │            │
│  │  LandingPage     │ │ (Future)     │ │  ProductCard     │            │
│  │  ProductPage     │ │              │ │  CartWidget      │            │
│  │  CheckoutPage    │ │              │ │  NavBar          │            │
│  │  AdminPage       │ │              │ │  AuthForms       │            │
│  │  ProfilePage     │ │              │ │  PaymentWidgets  │            │
│  └────────┬─────────┘ └──────────────┘ └────────┬─────────┘            │
│           │                                      │                      │
│           └──────────────────┬───────────────────┘                      │
│                              ▼                                          │
│  ┌────────────────────────────────────────────────────────────────────┐ │
│  │                      Provider Layer                                 │ │
│  │  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐ ┌─────────────┐  │ │
│  │  │AuthProvider │ │CartProvider │ │ProductProv. │ │OrderProvider│  │ │
│  │  └──────┬──────┘ └──────┬──────┘ └──────┬──────┘ └──────┬──────┘  │ │
│  │         │               │               │               │          │ │
│  │  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐ ┌─────────────┐  │ │
│  │  │PaymentProv. │ │UserProvider │ │ReviewProv.  │ │LogoProvider │  │ │
│  │  └──────┬──────┘ └──────┬──────┘ └──────┬──────┘ └──────┬──────┘  │ │
│  └─────────┼───────────────┼───────────────┼───────────────┼──────────┘ │
│            └───────────────┴───────────────┴───────────────┘            │
│                                    │                                     │
│                                    ▼                                     │
│  ┌────────────────────────────────────────────────────────────────────┐ │
│  │                       Core Services                                 │ │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐    │ │
│  │  │  ChapaService   │  │ TelebirrService │  │  OrderProcessor │    │ │
│  │  │  - initialize   │  │  - initialize   │  │  - createOrder  │    │ │
│  │  │  - verify       │  │  - verify       │  │  - updateStatus │    │ │
│  │  │  - openCheckout │  │  - openCheckout │  │  - processItems │    │ │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘    │ │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐    │ │
│  │  │LogoStorageServ. │  │PaymentVerifServ.│  │ CheckoutService │    │ │
│  │  │  - storeTemp    │  │  - verify       │  │  - process      │    │ │
│  │  │  - finalize     │  │  - persist      │  │  - complete     │    │ │
│  │  │  - delete       │  │  - retry        │  │  - notify       │    │ │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘    │ │
│  └────────────────────────────────────────────────────────────────────┘ │
│                                    │                                     │
└────────────────────────────────────┼─────────────────────────────────────┘
                                     │
                                     ▼
┌────────────────────────────────────────────────────────────────────────┐
│                         External Services                               │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                         Supabase                                 │   │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │   │
│  │  │  PostgreSQL  │  │     Auth     │  │   Storage    │          │   │
│  │  │  Database    │  │   Service    │  │   Buckets    │          │   │
│  │  └──────────────┘  └──────────────┘  └──────────────┘          │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐     │
│  │   Chapa API      │  │   Telebirr API   │  │  Node.js Server  │     │
│  │   (Payments)     │  │   (Mobile Money) │  │  (Email/Proxy)   │     │
│  └──────────────────┘  └──────────────────┘  └──────────────────┘     │
└────────────────────────────────────────────────────────────────────────┘
```

---

## 4. Subsystem Decomposition

### 4.1 Subsystem Overview

The application is decomposed into the following subsystems:

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    Custom Ware Clothes System                            │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐    │
│  │             │  │             │  │             │  │             │    │
│  │    AUTH     │  │   CATALOG   │  │    CART     │  │   ORDER     │    │
│  │  SUBSYSTEM  │  │  SUBSYSTEM  │  │  SUBSYSTEM  │  │  SUBSYSTEM  │    │
│  │             │  │             │  │             │  │             │    │
│  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘    │
│         │                │                │                │            │
│         └────────────────┴────────────────┴────────────────┘            │
│                                   │                                      │
│  ┌─────────────┐  ┌─────────────┐│┌─────────────┐  ┌─────────────┐     │
│  │             │  │             │││             │  │             │     │
│  │   PAYMENT   │  │    LOGO     │││   REVIEW    │  │    ADMIN    │     │
│  │  SUBSYSTEM  │  │  SUBSYSTEM  │││  SUBSYSTEM  │  │  SUBSYSTEM  │     │
│  │             │  │             │││             │  │             │     │
│  └─────────────┘  └─────────────┘│└─────────────┘  └─────────────┘     │
│                                   │                                      │
│  ┌─────────────┐  ┌─────────────┐│┌─────────────┐                       │
│  │             │  │             │││             │                       │
│  │NOTIFICATION │  │   STORAGE   │││    USER     │                       │
│  │  SUBSYSTEM  │  │  SUBSYSTEM  │││  SUBSYSTEM  │                       │
│  │             │  │             │││             │                       │
│  └─────────────┘  └─────────────┘│└─────────────┘                       │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

### 4.2 Subsystem Descriptions

#### 4.2.1 Authentication Subsystem

| Component                | Responsibility                          |
| ------------------------ | --------------------------------------- |
| AuthProvider             | Manages authentication state            |
| LoginFormNotifier        | Handles login form state and validation |
| RegistrationFormNotifier | Handles registration form state         |
| EmailVerificationHandler | Processes email verification            |
| OAuthCallbackHandler     | Handles Google OAuth callbacks          |
| PasswordResetUtils       | Password reset flow utilities           |

**Dependencies**: Supabase Auth, Google OAuth

#### 4.2.2 Catalog Subsystem

| Component              | Responsibility                         |
| ---------------------- | -------------------------------------- |
| ProductProvider        | Manages product list state             |
| CategoryProvider       | Manages category data                  |
| ProductView            | Product data fetching and presentation |
| ProductCard            | Product display widget                 |
| ProductVariantSelector | Size/color selection                   |

**Dependencies**: Supabase Database, Storage

#### 4.2.3 Cart Subsystem

| Component    | Responsibility                        |
| ------------ | ------------------------------------- |
| CartProvider | Manages cart state                    |
| CartNotifier | Cart operations (add, remove, update) |
| CartView     | Cart data presentation                |
| CartWidget   | Cart UI components                    |

**Dependencies**: Auth Subsystem, Catalog Subsystem

#### 4.2.4 Order Subsystem

| Component              | Responsibility                |
| ---------------------- | ----------------------------- |
| OrderProvider          | Manages order state           |
| OrderProcessor         | Order creation and processing |
| OrderCompletionService | Order finalization            |
| OrderView              | Order data presentation       |

**Dependencies**: Cart Subsystem, Payment Subsystem

#### 4.2.5 Payment Subsystem

| Component                  | Responsibility                       |
| -------------------------- | ------------------------------------ |
| PaymentProvider            | Manages payment state                |
| ChapaService               | Chapa payment integration            |
| TelebirrService            | Telebirr payment integration         |
| PaymentVerificationService | Payment verification and persistence |
| ChapaErrorHandler          | Payment error handling               |
| ChapaRetryHandler          | Payment retry logic                  |
| RetryQueueService          | Failed payment retry queue           |

**Dependencies**: Order Subsystem, External Payment APIs

#### 4.2.6 Logo Customization Subsystem

| Component            | Responsibility            |
| -------------------- | ------------------------- |
| LogoProvider         | Manages logo state        |
| LogoStorageService   | Logo upload and storage   |
| LogoPaymentProcessor | Logo payment processing   |
| LogoUploader         | Logo upload widget        |
| ImageControls        | Logo positioning controls |

**Dependencies**: Storage Subsystem, Payment Subsystem

#### 4.2.7 Review Subsystem

| Component      | Responsibility       |
| -------------- | -------------------- |
| ReviewProvider | Manages review state |
| ReviewPage     | Review submission UI |

**Dependencies**: Auth Subsystem, Catalog Subsystem

#### 4.2.8 Admin Subsystem

| Component          | Responsibility           |
| ------------------ | ------------------------ |
| AdminPage          | Admin dashboard          |
| ProductTab         | Product management       |
| OrdersTab          | Order management         |
| StockManagementTab | Inventory management     |
| TransactionsTab    | Payment history          |
| ColorManagementTab | Color mapping management |

**Dependencies**: All other subsystems

#### 4.2.9 Notification Subsystem

| Component                   | Responsibility            |
| --------------------------- | ------------------------- |
| EmailService                | Email sending abstraction |
| NodemailerService           | Nodemailer integration    |
| OrderNotificationService    | Order email notifications |
| PurchaseNotificationService | Purchase confirmations    |

**Dependencies**: Node.js Server

#### 4.2.10 Storage Subsystem

| Component                | Responsibility         |
| ------------------------ | ---------------------- |
| Supabase Storage         | File storage           |
| ImageOptimizationService | Image processing       |
| temp-logos bucket        | Temporary logo storage |
| custom-uploads bucket    | Permanent logo storage |

**Dependencies**: Supabase Storage

### 4.3 Subsystem Interaction Diagram

```
┌──────────────────────────────────────────────────────────────────────────┐
│                        Subsystem Interactions                             │
└──────────────────────────────────────────────────────────────────────────┘

                              ┌─────────────┐
                              │    AUTH     │
                              │  SUBSYSTEM  │
                              └──────┬──────┘
                                     │
                    ┌────────────────┼────────────────┐
                    │                │                │
                    ▼                ▼                ▼
            ┌─────────────┐  ┌─────────────┐  ┌─────────────┐
            │   CATALOG   │  │    USER     │  │    ADMIN    │
            │  SUBSYSTEM  │  │  SUBSYSTEM  │  │  SUBSYSTEM  │
            └──────┬──────┘  └─────────────┘  └──────┬──────┘
                   │                                  │
                   │         ┌─────────────┐         │
                   └────────►│    CART     │◄────────┘
                             │  SUBSYSTEM  │
                             └──────┬──────┘
                                    │
                   ┌────────────────┼────────────────┐
                   │                │                │
                   ▼                ▼                ▼
           ┌─────────────┐  ┌─────────────┐  ┌─────────────┐
           │    LOGO     │  │   ORDER     │  │   REVIEW    │
           │  SUBSYSTEM  │  │  SUBSYSTEM  │  │  SUBSYSTEM  │
           └──────┬──────┘  └──────┬──────┘  └─────────────┘
                  │                │
                  │                ▼
                  │        ┌─────────────┐
                  └───────►│   PAYMENT   │
                           │  SUBSYSTEM  │
                           └──────┬──────┘
                                  │
                   ┌──────────────┼──────────────┐
                   │              │              │
                   ▼              ▼              ▼
           ┌─────────────┐ ┌───────────┐ ┌─────────────┐
           │NOTIFICATION │ │  STORAGE  │ │   RETRY     │
           │  SUBSYSTEM  │ │ SUBSYSTEM │ │   QUEUE     │
           └─────────────┘ └───────────┘ └─────────────┘
```

---

## 5. Hardware/Software Mapping

### 5.1 Deployment Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         CLIENT DEVICES                                   │
│                                                                          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐                   │
│  │  Web Browser │  │   Android    │  │     iOS      │                   │
│  │  (Chrome,    │  │   Device     │  │   Device     │                   │
│  │   Firefox,   │  │              │  │              │                   │
│  │   Safari)    │  │              │  │              │                   │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘                   │
│         │                 │                 │                            │
│  ┌──────────────┐  ┌──────────────┐                                     │
│  │   Windows    │  │    macOS     │                                     │
│  │   Desktop    │  │   Desktop    │                                     │
│  └──────┬───────┘  └──────┬───────┘                                     │
│         │                 │                                              │
└─────────┴─────────────────┴──────────────────────────────────────────────┘
          │                 │
          └────────┬────────┘
                   │ HTTPS
                   ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                         CLOUD SERVICES                                   │
│                                                                          │
│  ┌─────────────────────────────────────────────────────────────────┐    │
│  │                        Supabase Cloud                            │    │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │    │
│  │  │  PostgreSQL  │  │  Auth Server │  │   Storage    │          │    │
│  │  │   Database   │  │  (GoTrue)    │  │   (S3-like)  │          │    │
│  │  │              │  │              │  │              │          │    │
│  │  │  - users     │  │  - JWT       │  │  - temp-logos│          │    │
│  │  │  - products  │  │  - OAuth     │  │  - custom-   │          │    │
│  │  │  - orders    │  │  - Sessions  │  │    uploads   │          │    │
│  │  │  - payments  │  │              │  │  - product-  │          │    │
│  │  │  - reviews   │  │              │  │    images    │          │    │
│  │  └──────────────┘  └──────────────┘  └──────────────┘          │    │
│  │                                                                  │    │
│  │  ┌──────────────┐  ┌──────────────┐                             │    │
│  │  │ Edge Functions│  │  Realtime   │                             │    │
│  │  │  (Webhooks)  │  │  (WebSocket) │                             │    │
│  │  └──────────────┘  └──────────────┘                             │    │
│  └─────────────────────────────────────────────────────────────────┘    │
│                                                                          │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐      │
│  │   Vercel/Netlify │  │    Chapa API     │  │   Telebirr API   │      │
│  │   (Web Hosting)  │  │   (Payments)     │  │   (Mobile Money) │      │
│  │                  │  │                  │  │                  │      │
│  │  - Static files  │  │  - Initialize    │  │  - Initialize    │      │
│  │  - Node.js       │  │  - Verify        │  │  - Verify        │      │
│  │    serverless    │  │  - Webhooks      │  │  - Webhooks      │      │
│  └──────────────────┘  └──────────────────┘  └──────────────────┘      │
│                                                                          │
│  ┌──────────────────┐  ┌──────────────────┐                             │
│  │  Google OAuth    │  │   SMTP Server    │                             │
│  │   (Identity)     │  │   (Email)        │                             │
│  └──────────────────┘  └──────────────────┘                             │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

### 5.2 Technology Stack

| Layer              | Technology           | Version | Purpose              |
| ------------------ | -------------------- | ------- | -------------------- |
| Frontend Framework | Flutter              | 3.7.2+  | Cross-platform UI    |
| Language           | Dart                 | 3.0+    | Application logic    |
| State Management   | Riverpod             | 2.0+    | Reactive state       |
| Backend            | Supabase             | Latest  | BaaS platform        |
| Database           | PostgreSQL           | 15+     | Data persistence     |
| Authentication     | Supabase Auth        | Latest  | User management      |
| File Storage       | Supabase Storage     | Latest  | Images, logos        |
| Payment Gateway    | Chapa                | v1      | Card/mobile payments |
| Payment Gateway    | Telebirr             | v1      | Mobile money         |
| Email Server       | Node.js + Nodemailer | 18+     | Email notifications  |
| Web Hosting        | Vercel/Netlify       | Latest  | Static hosting       |

---

## 6. Data Persistence Management

### 6.1 Database Schema Overview

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        Database Schema                                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  ┌─────────────┐         ┌─────────────┐         ┌─────────────┐       │
│  │   users     │         │  products   │         │ categories  │       │
│  │─────────────│         │─────────────│         │─────────────│       │
│  │ id (PK)     │         │ id (PK)     │◄────────│ id (PK)     │       │
│  │ email       │         │ name        │         │ name        │       │
│  │ fullname    │         │ description │         └─────────────┘       │
│  │ phone       │         │ price       │                                │
│  │ address     │         │ sizes       │                                │
│  │ role        │         │ colors      │                                │
│  │ created_at  │         │ image_url   │                                │
│  │ last_login  │         │ category_id │                                │
│  └──────┬──────┘         │ stock_qty   │                                │
│         │                └──────┬──────┘                                │
│         │                       │                                        │
│         │                       │                                        │
│         │                ┌──────┴──────┐                                │
│         │                │  product_   │                                │
│         │                │  variants   │                                │
│         │                │─────────────│                                │
│         │                │ id (PK)     │                                │
│         │                │ product_id  │                                │
│         │                │ color       │                                │
│         │                │ size        │                                │
│         │                │ stock_qty   │                                │
│         │                └──────┬──────┘                                │
│         │                       │                                        │
│    ┌────┴────┐            ┌─────┴─────┐                                 │
│    │         │            │           │                                 │
│    ▼         ▼            ▼           ▼                                 │
│ ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐                        │
│ │ orders  │ │cart_items│ │order_   │ │ reviews │                        │
│ │─────────│ │─────────│ │ items   │ │─────────│                        │
│ │ id (PK) │ │ id (PK) │ │─────────│ │ id (PK) │                        │
│ │ user_id │ │ user_id │ │ id (PK) │ │ user_id │                        │
│ │ email   │ │product_id│ │order_id │ │product_id│                       │
│ │ total   │ │variant_id│ │product_id│ │ rating  │                       │
│ │ status  │ │ quantity │ │ quantity│ │ review  │                        │
│ │ payment │ │ price   │ │ price   │ │ created │                        │
│ │ _status │ └─────────┘ │ color   │ └─────────┘                        │
│ └────┬────┘             └─────────┘                                     │
│      │                                                                   │
│      │                                                                   │
│ ┌────┴────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐                     │
│ │payments │  │custom_  │  │ retry_  │  │ contact_│                     │
│ │─────────│  │ logos   │  │ queue   │  │messages │                     │
│ │ id (PK) │  │─────────│  │─────────│  │─────────│                     │
│ │ user_id │  │ id (PK) │  │ id (PK) │  │ id (PK) │                     │
│ │order_id │  │ user_id │  │ op_type │  │ name    │                     │
│ │ amount  │  │order_id │  │ data    │  │ email   │                     │
│ │ status  │  │ file_name│ │ error   │  │ subject │                     │
│ │ tx_ref  │  │public_url│ │ retries │  │ message │                     │
│ │ method  │  │ is_paid │  │ status  │  │ is_read │                     │
│ │ verified│  │position │  │next_retry│ │ created │                     │
│ └─────────┘  └─────────┘  └─────────┘  └─────────┘                     │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

### 6.2 Data Access Patterns

| Pattern                | Implementation    | Use Case                  |
| ---------------------- | ----------------- | ------------------------- |
| Direct Query           | Supabase Client   | Simple CRUD operations    |
| Real-time Subscription | Supabase Realtime | Order status updates      |
| Batch Operations       | Transaction-like  | Order creation with items |
| Caching                | Provider State    | Product catalog           |
| Optimistic Updates     | Local state first | Cart operations           |

### 6.3 Storage Buckets

| Bucket           | Purpose                                | Access              |
| ---------------- | -------------------------------------- | ------------------- |
| `temp-logos`     | Temporary logo storage during checkout | Authenticated users |
| `custom-uploads` | Permanent logo storage after payment   | Authenticated users |
| `product-images` | Product catalog images                 | Public              |

---

## 7. Access Control and Security

### 7.1 Authentication Flow

```
┌──────────────────────────────────────────────────────────────────────────┐
│                     Authentication Flow                                   │
└──────────────────────────────────────────────────────────────────────────┘

Email/Password Login:
┌──────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐
│ User │───►│  Login   │───►│ Supabase │───►│  JWT     │
│      │    │  Form    │    │   Auth   │    │  Token   │
└──────┘    └──────────┘    └──────────┘    └────┬─────┘
                                                  │
                                                  ▼
                                            ┌──────────┐
                                            │ Session  │
                                            │ Storage  │
                                            └──────────┘

Google OAuth Login:
┌──────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐
│ User │───►│  OAuth   │───►│  Google  │───►│ Callback │───►│  JWT     │
│      │    │  Button  │    │  Consent │    │ Handler  │    │  Token   │
└──────┘    └──────────┘    └──────────┘    └──────────┘    └──────────┘
```

### 7.2 Authorization Matrix

| Role  | Products | Cart | Orders   | Payments | Admin | Reviews  |
| ----- | -------- | ---- | -------- | -------- | ----- | -------- |
| Guest | Read     | -    | -        | -        | -     | Read     |
| User  | Read     | CRUD | Read Own | Read Own | -     | CRUD Own |
| Admin | CRUD     | -    | Read All | Read All | Full  | Read All |

### 7.3 Row Level Security (RLS) Policies

```sql
-- Users can only read their own data
CREATE POLICY "Users read own data" ON users
  FOR SELECT USING (auth.uid() = id);

-- Users can only modify their own cart
CREATE POLICY "Users manage own cart" ON cart_items
  FOR ALL USING (auth.uid() = user_id);

-- Users can only view their own orders
CREATE POLICY "Users view own orders" ON orders
  FOR SELECT USING (auth.uid() = user_id);

-- Admins can view all orders
CREATE POLICY "Admins view all orders" ON orders
  FOR SELECT USING (
    EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
  );
```

### 7.4 Security Measures

| Measure                  | Implementation               |
| ------------------------ | ---------------------------- |
| Password Hashing         | Supabase Auth (bcrypt)       |
| JWT Tokens               | Short-lived access tokens    |
| HTTPS                    | All communications encrypted |
| Input Validation         | Client and server-side       |
| SQL Injection Prevention | Parameterized queries        |
| XSS Prevention           | Flutter's built-in escaping  |
| CORS                     | Configured on Supabase       |
| Rate Limiting            | Supabase built-in            |

---

## 8. References

1. Flutter Architecture Documentation - https://docs.flutter.dev/app-architecture
2. Riverpod Documentation - https://riverpod.dev/docs/introduction/getting_started
3. Supabase Architecture - https://supabase.com/docs/guides/getting-started/architecture
4. Clean Architecture by Robert C. Martin
5. Design Patterns: Elements of Reusable Object-Oriented Software

---

## 9. Annexes

### Annex A: Configuration Files

| File                    | Purpose                       |
| ----------------------- | ----------------------------- |
| `lib/config.dart`       | API keys, URLs, feature flags |
| `pubspec.yaml`          | Flutter dependencies          |
| `analysis_options.yaml` | Linting rules                 |
| `server/.env`           | Email server configuration    |

### Annex B: Environment Variables

| Variable          | Purpose           | Location    |
| ----------------- | ----------------- | ----------- |
| SUPABASE_URL      | Database URL      | config.dart |
| SUPABASE_ANON_KEY | Public API key    | config.dart |
| CHAPA_SECRET_KEY  | Payment API key   | config.dart |
| SMTP_HOST         | Email server      | server/.env |
| SMTP_USER         | Email credentials | server/.env |

---

_Document Version: 1.0_
_Last Updated: December 2025_
