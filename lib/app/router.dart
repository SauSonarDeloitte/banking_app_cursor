import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:talker_flutter/talker_flutter.dart';

import 'service_locator.dart';
import '../core/helpers/go_router_refresh_stream.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/accounts/presentation/screens/dashboard_screen.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/transfers/presentation/screens/transfer_screen.dart';
import '../features/cards/presentation/screens/cards_screen.dart';
import '../features/bill_payments/presentation/screens/bill_payments_screen.dart';
import '../shared/widgets/main_shell.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

final GoRouterRefreshStream _authRefresh = GoRouterRefreshStream(sl<AuthCubit>().stream);

GoRouter createRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    refreshListenable: _authRefresh,
    initialLocation: sl<AuthCubit>().state.isAuthenticated ? '/dashboard' : '/login',
    redirect: (context, state) {
      final isLoggingIn = state.matchedLocation == '/login';
      final authed = sl<AuthCubit>().state.isAuthenticated;
      if (!authed && !isLoggingIn) {
        return '/login';
      }
      if (authed && isLoggingIn) {
        return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/transfers',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: TransferScreen(),
            ),
          ),
          GoRoute(
            path: '/cards',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: CardsScreen(),
            ),
          ),
          GoRoute(
            path: '/bill-payments',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: BillPaymentsScreen(),
            ),
          ),
          GoRoute(
            path: '/logs',
            pageBuilder: (context, state) => NoTransitionPage(
              child: TalkerScreen(
                talker: sl(),
              ),
            ),
          ),
        ],
      ),
    ],
    observers: [TalkerRouteObserver(sl<Talker>())]
  );
}
