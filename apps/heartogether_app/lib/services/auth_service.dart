import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _googleSignIn = GoogleSignIn();

  Stream<User?> authState() => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signInEmail(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(), 
        password: password
      );
      debugPrint('✅ Sign in successful for user: ${credential.user?.uid}');
      return credential;
    } catch (e) {
      debugPrint('❌ Sign in error: $e');
      // Provide more user-friendly error messages
      if (e.toString().contains('user-not-found')) {
        throw Exception('No account found with this email address');
      } else if (e.toString().contains('wrong-password')) {
        throw Exception('Incorrect password');
      } else if (e.toString().contains('invalid-email')) {
        throw Exception('Invalid email address');
      } else if (e.toString().contains('user-disabled')) {
        throw Exception('This account has been disabled');
      } else if (e.toString().contains('too-many-requests')) {
        throw Exception('Too many failed attempts. Please try again later');
      } else if (e.toString().contains('network-request-failed')) {
        throw Exception('Network error. Please check your internet connection');
      } else {
        throw Exception('Sign in failed. Please try again');
      }
    }
  }

  Future<UserCredential> signUpEmail(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), 
        password: password
      );
      debugPrint('✅ Sign up successful for user: ${credential.user?.uid}');
      await _createUserProfile(credential.user!);
      return credential;
    } catch (e) {
      debugPrint('❌ Sign up error: $e');
      // Provide more user-friendly error messages
      if (e.toString().contains('email-already-in-use')) {
        throw Exception('An account already exists with this email address');
      } else if (e.toString().contains('invalid-email')) {
        throw Exception('Invalid email address');
      } else if (e.toString().contains('weak-password')) {
        throw Exception('Password is too weak. Please use at least 6 characters');
      } else if (e.toString().contains('network-request-failed')) {
        throw Exception('Network error. Please check your internet connection');
      } else {
        throw Exception('Sign up failed. Please try again');
      }
    }
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        debugPrint('❌ Google sign in cancelled by user');
        return null;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      debugPrint('✅ Google sign in successful for user: ${userCredential.user?.uid}');
      
      // Create user profile if it doesn't exist
      if (userCredential.user != null) {
        await _createUserProfile(userCredential.user!);
      }
      
      return userCredential;
    } catch (e) {
      debugPrint('❌ Google sign in error: $e');
      if (e.toString().contains('network-request-failed')) {
        throw Exception('Network error. Please check your internet connection');
      } else if (e.toString().contains('sign_in_canceled')) {
        throw Exception('Sign in was cancelled');
      } else {
        throw Exception('Google sign in failed. Please try again');
      }
    }
  }

  // Sign in with Facebook
  Future<UserCredential?> signInWithFacebook() async {
    try {
      // For now, return a placeholder implementation
      // In a real app, you would integrate with flutter_facebook_auth
      throw UnimplementedError('Facebook sign-in requires flutter_facebook_auth package');
    } catch (e) {
      debugPrint('Facebook sign in error: $e');
      return null;
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      debugPrint('✅ Password reset email sent to: $email');
    } catch (e) {
      debugPrint('❌ Password reset error: $e');
      if (e.toString().contains('user-not-found')) {
        throw Exception('No account found with this email address');
      } else if (e.toString().contains('invalid-email')) {
        throw Exception('Invalid email address');
      } else if (e.toString().contains('network-request-failed')) {
        throw Exception('Network error. Please check your internet connection');
      } else {
        throw Exception('Failed to send reset email. Please try again');
      }
    }
  }

  Future<void> _createUserProfile(User user) async {
    try {
      // Check if profile already exists
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        debugPrint('User profile already exists for ${user.uid}');
        return;
      }

      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': user.email ?? '',
        'displayName': user.displayName ?? '',
        'photoURL': user.photoURL ?? '',
        'age': 0,
        'location': '',
        'bio': '',
        'occupation': '',
        'interests': <String>[],
        'gender': '',
        'hearingStatus': '',
        'latitude': null,
        'longitude': null,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isProfileComplete': false,
      });
      
      debugPrint('User profile created successfully for ${user.uid}');
    } catch (e) {
      debugPrint('Error creating user profile: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      debugPrint('✅ User signed out successfully');
    } catch (e) {
      debugPrint('❌ Sign out error: $e');
      // Still complete sign out even if there's an error
      await _auth.signOut();
    }
  }
}
