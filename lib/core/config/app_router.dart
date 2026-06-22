import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/disease_detection/presentation/screens/home_screen.dart';
import '../../features/disease_detection/presentation/screens/camera_screen.dart';
import '../../features/disease_detection/presentation/screens/analysis_screen.dart';
import '../../features/disease_detection/presentation/screens/disease_detail_screen.dart';
import '../../features/disease_detection/domain/entities/disease_entity.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/history/presentation/screens/history_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/camera',
        name: 'camera',
        builder: (context, state) => const CameraScreen(),
      ),
      GoRoute(
        path: '/analysis',
        name: 'analysis',
        builder: (context, state) {
          final imagePath = state.extra as String? ?? '';
          return AnalysisScreen(imagePath: imagePath);
        },
      ),
      GoRoute(
        path: '/disease-detail',
        name: 'disease-detail',
        builder: (context, state) {
          final disease = state.extra as DiseaseEntity?;
          return DiseaseDetailScreen(disease: disease);
        },
      ),
      GoRoute(
        path: '/history',
        name: 'history',
        builder: (context, state) => const HistoryScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(child: Text('Page not found: ${state.uri}')),
    ),
  );
});
