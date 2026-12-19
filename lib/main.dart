import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/authentication/domain/providers/auth_providers.dart';
import 'routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/database/local_database.dart';
import 'core/database/inspect_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await LocalDatabase.database;
  
  await inspectDatabase();

  runApp(const ProviderScope(child: EncoreApp()));
}

class EncoreApp extends ConsumerWidget {
  const EncoreApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    ref.listen(authNotifierProvider, (_, __) {});
    
    return _AuthInitializer(
      child: MaterialApp.router(
        title: 'Encore',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: router,
      ),
    );
  }
}

class _AuthInitializer extends ConsumerStatefulWidget {
  final Widget child;
  const _AuthInitializer({required this.child});

  @override
  ConsumerState<_AuthInitializer> createState() => _AuthInitializerState();
}

class _AuthInitializerState extends ConsumerState<_AuthInitializer> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authNotifierProvider.notifier).checkAuthStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}