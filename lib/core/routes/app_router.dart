import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/auth/screens/forgot_password_screen.dart';
import '../../presentation/auth/screens/login_screen.dart';
import '../../presentation/auth/screens/register_screen.dart';
import '../../presentation/auth/screens/splash_screen.dart';
import '../../presentation/dashboard/screens/dashboard_screen.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../presentation/maps/screens/location_picker_screen.dart';
import '../../presentation/maps/screens/maps_screen.dart';
import '../../presentation/profile/screens/profile_screen.dart';
import '../../presentation/salary/screens/salary_screen.dart';
import '../../presentation/settings/screens/reports_screen.dart';
import '../../presentation/transactions/screens/transaction_form_screen.dart';
import '../../presentation/transactions/screens/transactions_screen.dart';
import '../../shared/widgets/main_shell.dart';
import '../providers/app_providers.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      final isLoading = authState.isLoading;
      final user = authState.valueOrNull;
      final isAuth = user != null;
      final onAuth =
          state.matchedLocation == '/login' ||
          state.matchedLocation == '/register' ||
          state.matchedLocation == '/forgot-password';
      final onSplash = state.matchedLocation == '/splash';

      if (isLoading && onSplash) return null;
      if (onSplash) return isAuth ? '/home' : '/login';
      if (!isAuth && !onAuth) return '/login';
      if (isAuth && onAuth) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(path: '/forgot-password', builder: (_, _) => const ForgotPasswordScreen()),
      GoRoute(
        path: '/transaction/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const TransactionFormScreen(),
      ),
      GoRoute(
        path: '/transaction/:id/edit',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => TransactionFormScreen(
          transactionId: state.pathParameters['id'],
        ),
      ),
      GoRoute(
        path: '/salary',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const SalaryScreen(),
      ),
      GoRoute(
        path: '/location/pick',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => LocationPickerScreen(
          initialLocation: state.extra as TransactionLocation?,
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) => MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/home', builder: (_, _) => const DashboardScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/transactions', builder: (_, _) => const TransactionsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/map', builder: (_, _) => const MapsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/reports', builder: (_, _) => const ReportsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen())],
          ),
        ],
      ),
    ],
  );
});
