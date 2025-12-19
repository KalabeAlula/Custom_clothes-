import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/Route.dart';
import 'package:custom_ware_clothes/utils/url_parameter_analyzer.dart';
import 'package:custom_ware_clothes/utils/error_recovery_manager.dart';
import 'package:custom_ware_clothes/utils/logger.dart';
import 'package:custom_ware_clothes/utils/oauth_callback_processor.dart';
import 'package:custom_ware_clothes/utils/url_cleaner.dart';
import 'package:custom_ware_clothes/Core/config_validator.dart';

import 'package:custom_ware_clothes/config.dart';
import 'package:flutter/foundation.dart';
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
      authOptions: const FlutterAuthClientOptions(
        // Use implicit flow for web to avoid PKCE code verifier issues
        // PKCE requires the code verifier to persist across redirects,
        // which can fail if the page is refreshed or opened in a new tab
        authFlowType: AuthFlowType.implicit,
      ),
    );

    AppLogger.d('Supabase initialized with URL: ${SupabaseConfig.url}');
    AppLogger.d('Supabase client ready: ${Supabase.instance.client.auth}');
    AppLogger.d('Auth flow type: implicit (for web compatibility)');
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

class _MyAppState extends ConsumerState<MyApp>
    with SingleTickerProviderStateMixin {
  bool _isProcessingOAuth = false;
  bool _showLoadingScreen = false;
  String? _oauthError; // Track OAuth error messages for error state display
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // Static flag to track if OAuth processing has been initiated across widget rebuilds
  // This provides idempotency protection at the app level
  // Requirements: 4.3, 4.4, 4.5
  static bool _oauthProcessingInitiated = false;

  @override
  void initState() {
    super.initState();

    // Initialize fade animation controller for smooth transitions
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    // Synchronously check for OAuth callback before first build
    // This ensures loading screen is shown immediately, preventing black screen
    // and hiding sensitive tokens from being visible in the URL bar
    if (OAuthCallbackProcessor.shouldProcessOnStart()) {
      // Idempotency check: Ensure we don't start duplicate OAuth processing
      // Requirements: 4.3, 4.4, 4.5
      if (_oauthProcessingInitiated) {
        AppLogger.w(
          'Duplicate OAuth callback detected - processing already initiated, skipping',
        );
        // Still show loading screen if processing is in progress elsewhere
        _showLoadingScreen = true;
        _fadeController.value = 1.0;
        return;
      }

      // Mark OAuth processing as initiated to prevent duplicates
      _oauthProcessingInitiated = true;
      _isProcessingOAuth = true;
      _showLoadingScreen = true;
      _fadeController.value = 1.0; // Start fully visible
      AppLogger.d('OAuth callback detected synchronously in initState');

      // Schedule async processing after first frame renders
      // This ensures the loading screen is displayed before processing begins
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleOAuthCallback();
      });
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _handleOAuthCallback() async {
    // Idempotency guard: Check if processing is already active
    // Requirements: 4.3, 4.4, 4.5
    if (!_isProcessingOAuth) {
      AppLogger.w(
        'OAuth callback handler called but processing not active - possible duplicate call, skipping',
      );
      return;
    }

    AppLogger.d('OAuth callback processing started...');

    // EARLY URL CLEANUP: Clean URL immediately after OAuth detection, before processing
    // This minimizes the time sensitive tokens are visible in the browser URL bar
    // Requirements: 2.1, 2.2, 2.3
    if (kIsWeb) {
      try {
        UrlCleaner.replaceUrl('/');
        AppLogger.d('OAuth tokens cleaned from URL (early cleanup)');
      } catch (e) {
        // Requirement 2.4: URL cleanup failure should not block authentication
        // Log the error and continue with OAuth processing
        AppLogger.e('URL cleanup failed, continuing with authentication: $e');
      }
    }

    try {
      final success = await OAuthCallbackProcessor.processCallback();
      AppLogger.d('OAuth callback processed: $success');

      // Requirement 1.5: Handle OAuth processing failure
      if (!success && mounted) {
        setState(() {
          _oauthError = 'Sign-in could not be completed. Please try again.';
        });
        AppLogger.e('OAuth processing returned failure');
        return; // Don't hide loading screen, show error state instead
      }
    } catch (e) {
      AppLogger.e('OAuth callback processing error: $e');
      // Requirement 1.5: Display error message instead of black screen
      if (mounted) {
        setState(() {
          _oauthError = 'An error occurred during sign-in. Please try again.';
        });
        return; // Don't hide loading screen, show error state instead
      }
    }

    if (mounted) {
      // Animate fade out before hiding loading screen
      await _fadeController.reverse();

      if (mounted) {
        setState(() {
          _isProcessingOAuth = false;
          _showLoadingScreen = false;
        });
        // Reset static flag to allow future OAuth callbacks after successful completion
        // This enables sign-out and sign-in again scenarios
        _oauthProcessingInitiated = false;
        AppLogger.d('OAuth processing completed, idempotency flag reset');
      }
    }
  }

  /// Handle "Try Again" button press - redirect to login page
  void _handleTryAgain() {
    setState(() {
      _oauthError = null;
      _isProcessingOAuth = false;
      _showLoadingScreen = false;
    });
    // Reset static flag to allow new OAuth attempts after error recovery
    // Requirements: 4.3, 4.4, 4.5
    _oauthProcessingInitiated = false;
    AppLogger.d('OAuth error recovery - idempotency flag reset for retry');
    // Navigation will happen through the normal app flow to login
  }

  /// Build the loading UI shown during OAuth processing
  /// Requirements: 3.1, 3.2, 3.3
  Widget _buildLoadingUI() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // App branding - logo placeholder with brand color
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.red[50],
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.checkroom, size: 40, color: Colors.red[200]),
        ),
        const SizedBox(height: 32),
        // Spinner with app branding colors (red[200])
        SizedBox(
          width: 40,
          height: 40,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.red[200]!),
          ),
        ),
        const SizedBox(height: 24),
        // "Signing you in..." message
        Text(
          'Signing you in...',
          style: TextStyle(
            fontSize: 18,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),
        // Subtle secondary message
        Text(
          'Please wait a moment',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[400],
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  /// Build the error UI shown when OAuth processing fails
  /// Requirements: 1.5, 3.5
  Widget _buildErrorUI() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Error icon with brand color
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.red[50],
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.error_outline, size: 40, color: Colors.red[300]),
        ),
        const SizedBox(height: 32),
        // Error message
        Text(
          'Sign-in Failed',
          style: TextStyle(
            fontSize: 20,
            color: Colors.grey[800],
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 12),
        // Detailed error message
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            _oauthError ?? 'An unexpected error occurred.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        const SizedBox(height: 32),
        // "Try Again" button that redirects to login
        ElevatedButton(
          onPressed: _handleTryAgain,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red[200],
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            elevation: 0,
          ),
          child: const Text(
            'Try Again',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen for auth state changes - must be in build method
    ref.listen(authStateProvider, (previous, next) {
      if (next.hasValue && next.value != null) {
        // Load cart data when user logs in
        ref.read(cartProvider.notifier).fetchCart();
      }
    });

    // Show loading screen while processing OAuth callback with smooth fade transition
    // Requirement 1.5, 3.5: Show error state when OAuth fails
    if (_showLoadingScreen) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.light,
          scaffoldBackgroundColor: Colors.white,
          primaryColor: Colors.red[200],
        ),
        home: FadeTransition(
          opacity: _fadeAnimation,
          child: Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child:
                  _oauthError != null
                      ? _buildErrorUI() // Show error state when OAuth fails
                      : _buildLoadingUI(), // Show loading state during processing
            ),
          ),
        ),
      );
    }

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
