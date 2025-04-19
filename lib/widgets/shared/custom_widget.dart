import 'package:flutter/material.dart';
import 'package:custom_ware_clothes/Web/features/auth/LoginWeb.dart';
import 'package:custom_ware_clothes/Web/features/auth/Signup.dart';

class TabsWeb extends StatelessWidget {
  final String title;
  final String route;

  const TabsWeb(this.title, {required this.route, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 120), // Set a maximum width
      child: TextButton(
        onPressed: () {
          // Print statement for debugging
          print('TabsWeb clicked in custom_widget: $title, route: $route');

          // Use rootNavigator to ensure we're using the top-level navigator
          switch (title) {
            case "Login":
              print('Login TabsWeb in custom_widget - using MaterialPageRoute');
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
              break;
            case "Sign Up":
              print(
                'Sign Up TabsWeb in custom_widget - using MaterialPageRoute',
              );
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(
                  builder: (context) => const RegistrationPage(),
                ),
              );
              break;
            case "Products":
              print(
                'Products TabsWeb in custom_widget - navigating to /Products',
              );
              Navigator.of(context, rootNavigator: true).pushNamed('/Products');
              break;
            default:
              Navigator.of(context, rootNavigator: true).pushNamed(route);
          }
        },
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        ),
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontFamily: 'Mona Sans',
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
