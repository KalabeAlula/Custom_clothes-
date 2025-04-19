import 'package:custom_ware_clothes/LoadingScreen.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/Route.dart';
import 'package:custom_ware_clothes/Web/features/Landing/LandingPageWeb.dart';
import 'package:custom_ware_clothes/config.dart';
import 'package:custom_ware_clothes/services/deep_link_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uni_links/uni_links.dart';
import 'dart:async';

// Provider for storing the latest deep link
final deepLinkProvider = StateProvider<Uri?>((ref) => null);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  runApp(ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  StreamSubscription? _deepLinkSubscription;

  @override
  void initState() {
    super.initState();

    // Use addPostFrameCallback to avoid modifying providers during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Listen for auth state changes
      ref.read(authStateProvider.stream).listen((user) {
        if (user != null) {
          // Load cart data when user logs in
          ref.read(cartProvider.notifier).fetchCart();
        }
      });

      // Initialize deep link handling
      _initDeepLinks();
    });
  }

  Future<void> _initDeepLinks() async {
    // Handle app opened from deep link while closed (initial link)
    try {
      final initialLink = await getInitialUri();
      if (initialLink != null) {
        _handleDeepLink(initialLink);
      }
    } catch (e) {
      debugPrint('Error retrieving initial deep link: $e');
    }

    // Handle app opened from deep link while in background
    _deepLinkSubscription = uriLinkStream.listen(
      (Uri? uri) {
        if (uri != null) {
          _handleDeepLink(uri);
        }
      },
      onError: (error) {
        debugPrint('Error in deep link stream: $error');
      },
    );
  }

  void _handleDeepLink(Uri uri) {
    debugPrint('Deep link received: $uri');

    // Store the deep link in the provider
    ref.read(deepLinkProvider.notifier).state = uri;

    // Check if the deep link is for password reset
    if (_isPasswordResetLink(uri)) {
      _handlePasswordResetLink(uri);
    } else {
      // Handle other deep links based on path segments
      final pathSegments = uri.pathSegments;

      if (pathSegments.isNotEmpty) {
        switch (pathSegments[0]) {
          case 'product':
            if (pathSegments.length > 1) {
              final productId = pathSegments[1];
              WidgetsBinding.instance.addPostFrameCallback((_) {
                Navigator.of(
                  context,
                ).pushNamed('/product-details', arguments: productId);
              });
            }
            break;
          case 'category':
            if (pathSegments.length > 1) {
              final categoryName = pathSegments[1];
              WidgetsBinding.instance.addPostFrameCallback((_) {
                Navigator.of(
                  context,
                ).pushNamed('/category', arguments: categoryName);
              });
            }
            break;
          case 'cart':
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.of(context).pushNamed('/cart');
            });
            break;
          default:
            debugPrint('Unknown deep link path: ${pathSegments[0]}');
        }
      }
    }
  }

  bool _isPasswordResetLink(Uri uri) {
    return uri.toString().contains('type=recovery') ||
        uri.fragment.contains('type=recovery') ||
        uri.toString().contains('access_token=') ||
        uri.toString().contains('error=access_denied') ||
        uri.fragment.contains('error=access_denied') ||
        uri.toString().contains('error_code=otp_expired') ||
        uri.fragment.contains('error_code=otp_expired') ||
        (uri.path.contains('reset-password') &&
            uri.queryParameters.containsKey('code'));
  }

  void _handlePasswordResetLink(Uri uri) {
    print('Password reset deep link detected: ${uri.toString()}');

    // Navigate to the reset password page (which will handle showing the appropriate message)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushReplacementNamed('/reset-password');
    });
  }

  void _handleInitialDeepLink() {
    // Check if the initial URL has query parameters (like auth fragments from password reset)
    final uri = Uri.base;

    print('Checking deep link: ${uri.toString()}');

    if (_isPasswordResetLink(uri)) {
      _handlePasswordResetLink(uri);
    }
  }

  @override
  void dispose() {
    _deepLinkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        primaryColor: Colors.red[200],
        colorScheme: ColorScheme.light(
          primary: Colors.red[200]!,
          secondary: Colors.red[200]!,
          background: Colors.white,
          surface: Colors.white,
        ),
      ),
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      home: const LandingPageWeb(),
      onGenerateRoute: (settings) => Routes.generateRoute(settings),
      navigatorObservers: [_NavigatorObserver()],
    );
  }
}

class _NavigatorObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    print('Navigator: Pushed ${route.settings.name}');
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    print('Navigator: Popped ${route.settings.name}');
  }
}
