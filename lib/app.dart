import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/providers.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/error_mapper.dart';
import 'views/auth/login_screen.dart';
import 'views/home/main_scaffold.dart';
import 'views/splash_screen.dart';
import 'widgets/error_state.dart';

class FashionStoreApp extends ConsumerWidget {
  const FashionStoreApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: authState.when(
        loading: () => const SplashScreen(),
        error:
            (error, _) => Scaffold(
              body: ErrorState(
                title: 'Unable to start app',
                message: mapErrorToMessage(error),
                onRetry: () => ref.invalidate(authStateProvider),
              ),
            ),
        data:
            (user) => user == null ? const LoginScreen() : const MainScaffold(),
      ),
    );
  }
}
