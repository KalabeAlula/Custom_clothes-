import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/Route.dart';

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
  print('Supabase client ready: ${Supabase.instance.client.auth != null}');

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
    // Get the current URL to determine initial route for web reset password flow
    final initialUrl = Uri.base.toString();
    String initialRoute = '/';

    print('Initial URL: $initialUrl');

    // Parse the fragment if it exists to find reset-password related params
    String? fragment = Uri.base.fragment;
    bool hasResetPasswordParams = false;

    if (fragment.isNotEmpty) {
      print('Found URL fragment: $fragment');
      if (fragment.contains('type=recovery') ||
          fragment.contains('access_token=') ||
          fragment.contains('code=')) {
        hasResetPasswordParams = true;
      }
    }

    // Check query parameters too
    final queryParams = Uri.base.queryParameters;
    if (queryParams.containsKey('code')) {
      hasResetPasswordParams = true;
    }

    // Check if we're on the reset password flow
    if (initialUrl.contains('/reset-password') || hasResetPasswordParams) {
      initialRoute = '/reset-password';
      print('Setting initial route to reset-password based on URL');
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
