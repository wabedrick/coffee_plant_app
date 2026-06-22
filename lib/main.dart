import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/config/app_router.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'features/disease_detection/presentation/providers/disease_detection_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Initialize the ML model on app start
    ref.watch(modelInitializationProvider);

    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Coffee Disease Detection',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
