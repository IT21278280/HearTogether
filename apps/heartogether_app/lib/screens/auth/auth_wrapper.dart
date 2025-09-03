import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../welcome_screen.dart';
import '../home/home_shell.dart';
import '../../theme/app_theme.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // Firebase is already initialized in main.dart, so directly check auth state
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        // Show loading while checking auth state
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Container(
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient,
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: Colors.white,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Loading...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        
        // If user is authenticated, go to home
        if (authSnapshot.hasData && authSnapshot.data != null) {
          return const HomeShell();
        }
        
        // If not authenticated, show welcome screen
        return const WelcomeScreen();
      },
    );
  }
}
