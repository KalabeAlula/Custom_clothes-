import 'package:custom_ware_clothes/Web/features/admin/admin_page.dart';
import 'package:custom_ware_clothes/Web/features/products/customizable_product_page.dart';
import 'package:custom_ware_clothes/Web/features/profile/profile_page.dart';
import 'package:custom_ware_clothes/widgets/cart/cart_drawer.dart';
import 'package:flutter/material.dart';
import 'package:custom_ware_clothes/Web/3DView.dart'; // Assuming ClothingCustomizer is defined here
import 'package:custom_ware_clothes/Web/features/Landing/LandingPageWeb.dart';

import 'package:custom_ware_clothes/Web/features/auth/LoginWeb.dart';
import 'package:custom_ware_clothes/Web/features/auth/Signup.dart';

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
      case '/ClothingCustomizer':
        return MaterialPageRoute(
          builder:
              (_) => LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 800) {
                    return _wrapWithDrawer(const ClothingCustomizer());
                  } else {
                    return _wrapWithDrawer(
                      const ClothingCustomizer(),
                    ); // Replace with MobileClothingCustomizer() if exists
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
      // Uncomment and adjust if you have a ContactPage implementation
      // case '/contacts':
      //   return MaterialPageRoute(
      //     builder: (_) => LayoutBuilder(
      //       builder: (context, constraints) {
      //         if (constraints.maxWidth > 800) {
      //           return _wrapWithDrawer(const ContactPage());
      //         } else {
      //           return _wrapWithDrawer(const ContactPage()); // Replace with MobileContactPage() if exists
      //         }
      //       },
      //     ),
      //     settings: settings,
      //   );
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
