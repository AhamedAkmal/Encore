import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/authentication/domain/providers/auth_providers.dart';
import 'routes.dart';

class PlaceholderLoginScreen extends StatelessWidget {
  const PlaceholderLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Use theme text style which adapts to light/dark mode
            Text(
              'Login Screen (Placeholder)', 
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.dashboard),
              child: const Text('Go to Dashboard'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => context.push(AppRoutes.register),
              child: const Text('Go to Register'),
            ),
          ],
        ),
      ),
    );
  }
}

class PlaceholderRegisterScreen extends StatelessWidget {
  const PlaceholderRegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Register Screen (Placeholder)', 
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.pop(),
              child: const Text('Back to Login'),
            ),
          ],
        ),
      ),
    );
  }
}

class PlaceholderDashboardScreen extends ConsumerWidget {
  const PlaceholderDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authNotifierProvider.notifier).logout();
              if (context.mounted) {
                context.go(AppRoutes.login);
              }
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Dashboard Screen (Placeholder)', 
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            if (user != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Theme text adapts automatically
                      Text('Welcome, ${user.displayName}', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(user.email, style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.go(AppRoutes.sessions),
              icon: const Icon(Icons.timeline_outlined),
              label: const Text('Session Timeline'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => context.go(AppRoutes.experiences),
              icon: const Icon(Icons.movie_outlined),
              label: const Text('My Experiences'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => context.go(AppRoutes.categories),
              icon: const Icon(Icons.category),
              label: const Text('Manage Categories'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => ref.read(authNotifierProvider.notifier).logout(),
              child: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}