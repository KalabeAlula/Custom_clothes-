import 'package:custom_ware_clothes/Web/3DView.dart';
import 'package:custom_ware_clothes/Web/features/Landing/LandingPageWeb.dart';
import 'package:custom_ware_clothes/Web/features/admin/AdminPage.dart';
import 'package:custom_ware_clothes/Web/features/auth/LoginWeb.dart';
import 'package:custom_ware_clothes/Web/features/products/ProductWeb.dart';
// import 'package:custom_ware_clothes/Web/LoginPage.dart';
// import 'package:custom_ware_clothes/Web/RegistrationPage.dart';
// import 'package:custom_ware_clothes/Web/ReviewPage.dart';
// import 'package:custom_ware_clothes/Web/ContactPage.dart';
import 'package:custom_ware_clothes/Web/features/auth/Signup.dart';
import 'package:flutter/material.dart';

class Routes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(
          builder:
              (_) => LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 800) {
                    return LandingPageWeb();
                  } else {
                    return LandingPageWeb(); // Or MobileLandingPage() if exists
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
                    return CustomizableProductPage();
                  } else {
                    return CustomizableProductPage(); // Or MobileProductPage() if exists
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
                    return ClothingCustomizer();
                  } else {
                    return ClothingCustomizer(); // Or MobileClothingCustomizer() if exists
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
                    return LoginPage();
                  } else {
                    return LoginPage(); // Or MobileLoginPage() if exists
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
                    return RegistrationPage();
                  } else {
                    return RegistrationPage(); // Or MobileRegistrationPage() if exists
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
                    return AdminPage();
                  } else {
                    return AdminPage(); // Or MobileReviewPage() if exists
                  }
                },
              ),
          settings: settings,
        );
      // case '/contacts':
      //   return MaterialPageRoute(
      //     builder: (_) => LayoutBuilder(
      //       builder: (context, constraints) {
      //         if (constraints.maxWidth > 800) {
      //           return ContactPage();
      //         } else {
      //           return ContactPage(); // Or MobileContactPage() if exists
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
                    return LandingPageWeb();
                  } else {
                    return LandingPageWeb();
                  }
                },
              ),
          settings: settings,
        );
    }
  }
}
