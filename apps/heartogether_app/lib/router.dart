import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/auth/signin_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/home/home_shell.dart';
import 'screens/profile/profile_completion_screen.dart';
import 'screens/match/preferences_screen.dart';
import 'screens/match/liked_profiles_screen.dart';
import 'screens/profile/profile_detail_screen.dart';
import 'screens/auth/auth_wrapper.dart';
import 'models/user_profile.dart' as models;

GoRouter buildRouter(WidgetRef ref) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final user = FirebaseAuth.instance.currentUser;
      final isAuthRoute = ['/signin', '/signup', '/', '/onboarding'].contains(state.matchedLocation);
      final isProfileRoute = ['/profile-completion'].contains(state.matchedLocation);
      
      // If user is not authenticated and trying to access protected routes
      if (user == null && !isAuthRoute && !isProfileRoute) {
        return '/';
      }
      
      // If user is authenticated and on auth routes (except onboarding), redirect to home
      if (user != null && ['/signin', '/signup', '/'].contains(state.matchedLocation)) {
        return '/home';
      }
      
      return null; // No redirect needed
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const AuthWrapper()),
      GoRoute(path: '/signin', builder: (_, __) => const SignInScreen()),
      GoRoute(path: '/signup', builder: (_, __) => const SignUpScreen()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/home', builder: (_, __) => const HomeShell()),
      GoRoute(path: '/profile-completion', builder: (_, __) => const ProfileCompletionScreen()),
      GoRoute(path: '/preferences', builder: (_, __) => const PreferencesScreen()),
      GoRoute(path: '/liked-profiles', builder: (_, __) => const LikedProfilesScreen()),
      GoRoute(
        path: '/profile-detail',
        builder: (context, state) {
          final profile = state.extra as models.UserProfile?;
          return ProfileDetailScreen(profile: profile);
        },
      ),
    ],
  );
}
