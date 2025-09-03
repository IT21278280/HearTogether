import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:developer' as developer;

class AdminAuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static User? get currentUser => _auth.currentUser;
  static bool get isSignedIn => _auth.currentUser != null;

  // Initialize admin authentication - check if user is already signed in
  static Future<bool> initializeAuth() async {
    try {
      // Check if user is already authenticated
      if (_auth.currentUser != null) {
        final isAdmin = await _isValidAdmin(_auth.currentUser!.uid);
        if (isAdmin) {
          developer.log('Admin already authenticated: ${_auth.currentUser?.uid}', name: 'AdminAuthService');
          return true;
        } else {
          // Sign out if not a valid admin
          await _auth.signOut();
        }
      }
      return false;
    } catch (e) {
      developer.log('Failed to initialize auth: $e', name: 'AdminAuthService');
      return false;
    }
  }

  // Sign in with email and password
  static Future<bool> signInWithEmailAndPassword(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (credential.user != null) {
        // Verify user is an admin
        final isAdmin = await _isValidAdmin(credential.user!.uid);
        if (isAdmin) {
          developer.log('Admin signed in: ${credential.user?.email}', name: 'AdminAuthService');
          return true;
        } else {
          // Sign out if not an admin
          await _auth.signOut();
          developer.log('User is not an admin: ${credential.user?.email}', name: 'AdminAuthService');
          return false;
        }
      }
      return false;
    } catch (e) {
      developer.log('Failed to sign in: $e', name: 'AdminAuthService');
      return false;
    }
  }

  // Create admin account
  static Future<bool> createAdminAccount({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (credential.user != null) {
        // Update display name
        await credential.user!.updateDisplayName(name);
        
        // Create admin record
        await _createAdminRecord(credential.user!.uid, name: name, email: email);
        
        developer.log('Admin account created: $email', name: 'AdminAuthService');
        
        // Sign out after creation so user needs to sign in
        await _auth.signOut();
        return true;
      }
      return false;
    } catch (e) {
      developer.log('Failed to create admin account: $e', name: 'AdminAuthService');
      return false;
    }
  }

  // Create admin record in Firestore
  static Future<void> _createAdminRecord(String uid, {String? name, String? email}) async {
    try {
      final adminDoc = await _firestore.collection('admins').doc(uid).get();
      if (!adminDoc.exists) {
        final adminData = {
          'uid': uid,
          'role': 'admin',
          'isActive': true,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'permissions': ['users', 'posts', 'reports', 'matches'],
        };
        
        if (name != null && name.trim().isNotEmpty) {
          adminData['name'] = name.trim();
        }
        
        if (email != null && email.trim().isNotEmpty) {
          adminData['email'] = email.trim();
        }
        
        await _firestore.collection('admins').doc(uid).set(adminData);
        developer.log('Admin record created for: $uid', name: 'AdminAuthService');
      }
    } catch (e) {
      developer.log('Failed to create admin record: $e', name: 'AdminAuthService');
    }
  }

  // Check if user is a valid admin
  static Future<bool> _isValidAdmin(String uid) async {
    try {
      final adminDoc = await _firestore.collection('admins').doc(uid).get();
      return adminDoc.exists && (adminDoc.data()?['isActive'] == true);
    } catch (e) {
      developer.log('Failed to check admin validity: $e', name: 'AdminAuthService');
      return false;
    }
  }

  // Sign out
  static Future<void> signOut() async {
    try {
      await _auth.signOut();
      developer.log('Admin signed out', name: 'AdminAuthService');
    } catch (e) {
      developer.log('Failed to sign out: $e', name: 'AdminAuthService');
    }
  }

  // Check if current user is admin
  static Future<bool> isAdmin() async {
    try {
      if (!isSignedIn) return false;
      return await _isValidAdmin(_auth.currentUser!.uid);
    } catch (e) {
      developer.log('Failed to check admin status: $e', name: 'AdminAuthService');
      return false;
    }
  }
}
