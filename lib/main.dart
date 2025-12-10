import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/Route.dart';
import 'package:custom_ware_clothes/utils/url_parameter_analyzer.dart';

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

  print('Supabase initialized with URL: ${SupabaseConfig.url}');
  print('Supabase client ready: ${Supabase.instance.client.auth}');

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
      ref.listen(authStateProvider, (previous, next) {
        if (next.hasValue && next.value != null) {
          // Load cart data when user logs in
          ref.read(cartProvider.notifier).fetchCart();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    // Use enhanced URL parameter analysis for priority-based route determination
    String initialRoute;

    try {
      // Determine initial route using enhanced logic with proper error handling
      initialRoute = URLParameterAnalyzer.determineInitialRoute();

      // Check if we're explicitly on the reset password path
      if (Uri.base.path.contains('/reset-password')) {
        initialRoute = '/reset-password';
      }
    } catch (e) {
      // Handle malformed URLs gracefully - default to landing page
      initialRoute = '/';
    }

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
      initialRoute: initialRoute,
      onGenerateRoute: Routes.generateRoute,
    );
  }
}
