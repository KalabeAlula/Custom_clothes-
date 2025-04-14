import 'package:custom_ware_clothes/LoadingScreen.dart';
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

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: LandingPageWeb(),
      onGenerateRoute: (settings) => Routes.generateRoute(settings),
    );
  }
}
