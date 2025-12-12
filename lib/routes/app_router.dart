import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/api_list_screen.dart';
import '../screens/prefs_list_screen.dart';
import '../screens/prefs_new_screen.dart';
import '../screens/prefs_detail_screen.dart';

class AppRouter {
  static GoRouter get router => _router;

  static final GoRouter _router = GoRouter(
    initialLocation: '/api-list',
    routes: [
      GoRoute(
        path: '/api-list',
        name: 'api-list',
        builder: (context, state) => const ApiListScreen(),
      ),
      GoRoute(
        path: '/prefs',
        name: 'prefs',
        builder: (context, state) => const PrefsListScreen(),
        routes: [
          GoRoute(
            path: 'new',
            name: 'prefs-new',
            builder: (context, state) => const PrefsNewScreen(),
          ),
          GoRoute(
            path: ':id',
            name: 'prefs-detail',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return PrefsDetailScreen(id: id);
            },
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64),
            const SizedBox(height: 16),
            Text('Ruta no encontrada: ${state.uri}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/api-list'),
              child: const Text('Ir al inicio'),
            ),
          ],
        ),
      ),
    ),
  );
}

