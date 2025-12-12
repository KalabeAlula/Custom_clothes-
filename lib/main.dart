import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/Route.dart';
import 'package:custom_ware_clothes/utils/url_parameter_analyzer.dart';
import 'package:custom_ware_clothes/utils/error_recovery_manager.dart';
import 'package:custom_ware_clothes/utils/logger.dart';
import 'package:custom_ware_clothes/utils/oauth_callback_processor.dart';
import 'package:custom_ware_clothes/Core/config_validator.dart';

import 'package:custom_ware_clothes/config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Determine environment (could be set via environment variables or build configuration)
  // For now, defaulting to development - this should be configurable in production
  ConfigValidator.setEnvironment(Environment.development);

  // Validate configuration at startup
  final configResult = ConfigValidator.validateStartupConfiguration();
  ConfigValidator.logConfigurationErrors(configResult);

  // Initialize Supabase only if configuration is valid
  if (configResult.isValid || configResult.errors.isEmpty) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );

    AppLogger.d('Supabase initialized with URL: ${SupabaseConfig.url}');
    AppLogger.d('Supabase client ready: ${Supabase.instance.client.auth}');
  } else {
    AppLogger.e(
      'Configuration validation failed - some features may not work properly',
    );
  }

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
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Process OAuth callback if present
      if (OAuthCallbackProcessor.shouldProcessOnStart()) {
        AppLogger.d('Processing OAuth callback on app start');
        await OAuthCallbackProcessor.processCallback();
      }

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
      // Determine initial route using enhanced logic with comprehensive error handling
      initialRoute = _determineInitialRouteWithErrorHandling();

      AppLogger.d('Initial route determined: $initialRoute');
    } catch (e, stackTrace) {
      // Handle JavaScript errors and routing failures gracefully
      ErrorRecoveryManager.handleJavaScriptError(
        e,
        context: 'main_app_routing',
      );
      ErrorRecoveryManager.logAuthenticationError(
        'routing_failure',
        e,
        additionalContext: {
          'stack_trace': stackTrace.toString(),
          'uri_base': Uri.base.toString(),
        },
      );

      // Fallback to safe default route
      initialRoute = ErrorRecoveryManager.getRecoveryRoute(e);
      AppLogger.e(
        'Routing error handled, falling back to: $initialRoute',
        criticalError: true,
      );
    }

    return MaterialApp(
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        primaryColor: Colors.red[200],
        colorScheme: ColorScheme.light(
          primary: Colors.red[200]!,
          secondary: Colors.red[200]!,
          surface: Colors.white,
        ),
      ),
      debugShowCheckedModeBanner: false,
      initialRoute: initialRoute,
      onGenerateRoute: _generateRouteWithErrorHandling,
    );
  }

  /// Enhanced route determination with comprehensive error handling and fallback logic
  String _determineInitialRouteWithErrorHandling() {
    try {
      // Step 1: Check for explicit path-based routing first
      final currentPath = Uri.base.path;
      if (currentPath.contains('/reset-password')) {
        AppLogger.d('Explicit reset password path detected');
        return '/reset-password';
      }

      // Step 2: Use enhanced URL parameter analysis with error handling
      final routeType =
          URLParameterAnalyzer.analyzeParametersWithErrorHandling();

      switch (routeType) {
        case RouteType.passwordReset:
          AppLogger.d('Password reset flow detected via parameters');
          return URLParameterAnalyzer.passwordResetRoute;
        case RouteType.oauthCallback:
          AppLogger.d('OAuth callback detected via parameters');
          return URLParameterAnalyzer.landingRoute;
        case RouteType.normal:
          AppLogger.d('Normal routing - defaulting to landing page');
          return URLParameterAnalyzer.landingRoute;
      }
    } catch (e) {
      // Log the error but don't let it crash the app
      ErrorRecoveryManager.logAuthenticationError(
        'route_determination',
        e,
        additionalContext: {
          'uri_base': Uri.base.toString(),
          'path': Uri.base.path,
          'query': Uri.base.query,
          'fragment': Uri.base.fragment,
        },
      );

      // Use fallback route determination
      return URLParameterAnalyzer.determineInitialRouteWithFallback();
    }
  }

  /// Enhanced route generation with error handling for JavaScript errors
  Route<dynamic>? _generateRouteWithErrorHandling(RouteSettings settings) {
    try {
      AppLogger.d('Generating route for: ${settings.name}');
      return Routes.generateRoute(settings);
    } catch (e, stackTrace) {
      // Handle route generation errors gracefully
      ErrorRecoveryManager.handleJavaScriptError(
        e,
        context: 'route_generation',
      );
      ErrorRecoveryManager.logAuthenticationError(
        'route_generation_failure',
        e,
        additionalContext: {
          'route_name': settings.name,
          'route_arguments': settings.arguments?.toString(),
          'stack_trace': stackTrace.toString(),
        },
      );

      // Fallback to landing page route
      AppLogger.e(
        'Route generation failed for ${settings.name}, falling back to landing page',
        criticalError: true,
      );

      // Create a fallback route to the landing page
      return Routes.generateRoute(
        RouteSettings(name: URLParameterAnalyzer.landingRoute),
      );
    }
  }
}
