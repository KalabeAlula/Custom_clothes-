import 'package:custom_ware_clothes/Web/Screens/admin/admin_page.dart';
import 'package:custom_ware_clothes/Web/Screens/about/about_page.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/ForgotPassword.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/ResetPassword.dart';
import 'package:custom_ware_clothes/Web/Screens/checkout/checkout_page.dart';
import 'package:custom_ware_clothes/Web/Screens/checkout/checkout_success_page.dart';
import 'package:custom_ware_clothes/Web/Screens/contact/contact_page.dart';
import 'package:custom_ware_clothes/Web/Screens/products/customizable_product_page.dart';
import 'package:custom_ware_clothes/Web/Screens/profile/profile_page.dart';
import 'package:custom_ware_clothes/Web/Screens/reviews/review_page.dart';

import 'package:custom_ware_clothes/model/cartItem.dart';
import 'package:custom_ware_clothes/widgets/cart/cart_drawer.dart';
import 'package:flutter/material.dart';

import 'package:custom_ware_clothes/Web/Screens/Landing/LandingPageWeb.dart';

import 'package:custom_ware_clothes/Web/Screens/auth/LoginWeb.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/Signup.dart';

// Uncomment and adjust these if you have corresponding mobile pages or fix imports
// import 'package:custom_ware_clothes/Web/LoginPage.dart';
// import 'package:custom_ware_clothes/Web/RegistrationPage.dart';
// import 'package:custom_ware_clothes/Web/ReviewPage.dart';
// import 'package:custom_ware_clothes/Web/ContactPage.dart';

class Routes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    // Wrap each page with CartDrawerWrapper to provide the cart drawer
    Widget _wrapWithDrawer(Widget page) {
      return CartDrawerWrapper(child: page);
    }

    switch (settings.name) {
      case '/':
        return MaterialPageRoute(
          builder:
              (_) => LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 800) {
                    return _wrapWithDrawer(const LandingPageWeb());
                  } else {
                    return _wrapWithDrawer(
                      const LandingPageWeb(),
                    ); // Replace with MobileLandingPage() if exists
                  }
                },
              ),
          settings: settings,
        );
      case '/Products':
        return MaterialPageRoute(
          builder:
              (_) => LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 800) {
                    return _wrapWithDrawer(const CustomizableProductPage());
                  } else {
                    return _wrapWithDrawer(
                      const CustomizableProductPage(),
                    ); // Replace with MobileProductPage() if exists
                  }
                },
              ),
          settings: settings,
        );
      case '/login':
        return MaterialPageRoute(
          builder:
              (_) => LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 800) {
                    return _wrapWithDrawer(
                      const LoginPage(),
                    ); // Matches import LoginWeb.dart
                  } else {
                    return _wrapWithDrawer(
                      const LoginPage(),
                    ); // Replace with MobileLoginPage() if exists
                  }
                },
              ),
          settings: settings,
        );
      case '/register':
        return MaterialPageRoute(
          builder:
              (_) => LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 800) {
                    return _wrapWithDrawer(
                      const RegistrationPage(),
                    ); // Matches import Signup.dart
                  } else {
                    return _wrapWithDrawer(
                      const RegistrationPage(),
                    ); // Replace with MobileRegistrationPage() if exists
                  }
                },
              ),
          settings: settings,
        );
      case '/forgot-password':
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordPage(),
          settings: settings,
        );
      case '/reset-password':
        // For reset-password route, don't use layout wrapper to avoid nav conflicts
        return PageRouteBuilder(
          pageBuilder:
              (context, animation, secondaryAnimation) => FadeTransition(
                opacity: animation,
                child: const ResetPasswordPage(),
              ),
          transitionDuration: const Duration(milliseconds: 300),
          settings: settings,
        );
      case '/admin':
        return MaterialPageRoute(
          builder:
              (_) => LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 800) {
                    return _wrapWithDrawer(const AdminPage());
                  } else {
                    return _wrapWithDrawer(
                      const AdminPage(),
                    ); // Replace with MobileAdminPage() if exists
                  }
                },
              ),
          settings: settings,
        );
      case '/profile':
        return MaterialPageRoute(
          builder:
              (_) => LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 800) {
                    return _wrapWithDrawer(const ProfilePage());
                  } else {
                    return _wrapWithDrawer(
                      const ProfilePage(),
                    ); // Same component for mobile and desktop
                  }
                },
              ),
          settings: settings,
        );
      case '/checkout':
        return MaterialPageRoute(
          builder: (_) => _wrapWithDrawer(const CheckoutPage()),
          settings: settings,
        );
      case '/checkout/success':
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder:
              (_) => _wrapWithDrawer(
                CheckoutSuccessPage(
                  txRef: args['txRef'] as String,
                  items: args['items'] as List<CartItem>,
                  total: args['total'] as double,
                  orderId: args['orderId'] as String?,
                  paymentMethod: args['paymentMethod'] as String,
                ),
              ),
          settings: settings,
        );
      case '/contacts':
        return MaterialPageRoute(
          builder:
              (_) => LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 800) {
                    return _wrapWithDrawer(const ContactPage());
                  } else {
                    return _wrapWithDrawer(
                      const ContactPage(),
                    ); // Replace with MobileContactPage() if exists
                  }
                },
              ),
          settings: settings,
        );
      case '/reviews':
        return MaterialPageRoute(
          builder:
              (_) => LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 800) {
                    return _wrapWithDrawer(const ReviewPage());
                  } else {
                    return _wrapWithDrawer(const ReviewPage());
                  }
                },
              ),
          settings: settings,
        );
      case '/about':
        return MaterialPageRoute(
          builder:
              (_) => LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 800) {
                    return _wrapWithDrawer(const AboutPage());
                  } else {
                    return _wrapWithDrawer(
                      const AboutPage(),
                    ); // Replace with MobileAboutPage() if exists
                  }
                },
              ),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder:
              (_) => LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 800) {
                    return _wrapWithDrawer(const LandingPageWeb());
                  } else {
                    return _wrapWithDrawer(
                      const LandingPageWeb(),
                    ); // Replace with MobileLandingPage() if exists
                  }
                },
              ),
          settings: settings,
        );
    }
  }
}
