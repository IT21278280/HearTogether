import 'package:go_router/go_router.dart';
import 'screens/dashboard_screen.dart';
import 'screens/users_screen.dart';
import 'screens/posts_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/settings_screen.dart';

GoRouter buildRouter() => GoRouter(
  initialLocation: '/dashboard',
  routes: [
    GoRoute(path: '/', redirect: (_, __) => '/dashboard'),
    GoRoute(path: '/dashboard', builder: (_, __) => const DashboardScreen()),
    GoRoute(path: '/users', builder: (_, __) => const UsersScreen()),
    GoRoute(path: '/posts', builder: (_, __) => const PostsScreen()),
    GoRoute(path: '/reports', builder: (_, __) => const ReportsScreen()),
    GoRoute(path: '/analytics', builder: (_, __) => const AnalyticsScreen()),
    GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
  ],
);
