import 'package:custom_ware_clothes/LoadingScreen.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/Route.dart';
import 'package:custom_ware_clothes/Web/features/Landing/LandingPageWeb.dart';
import 'package:custom_ware_clothes/config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
    });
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
