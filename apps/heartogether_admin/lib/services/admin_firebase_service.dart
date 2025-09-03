import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:developer' as developer;
import '../models/admin_models.dart';

class AdminFirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // User Management
  static Future<bool> createUser(Map<String, dynamic> userData) async {
    try {
      // Validate required fields first
      final requiredFields = ['displayName', 'email', 'age', 'location'];
      for (final field in requiredFields) {
        if (!userData.containsKey(field) || 
            userData[field] == null || 
            userData[field].toString().trim().isEmpty) {
          developer.log('Missing required field: $field', name: 'AdminFirebaseService');
          return false;
        }
      }

      // Validate email format
      final email = userData['email'].toString().trim();
      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
        developer.log('Invalid email format: $email', name: 'AdminFirebaseService');
        return false;
      }

      // Validate age
      final age = userData['age'] is int ? userData['age'] : int.tryParse(userData['age'].toString());
      if (age == null || age < 13 || age > 120) {
        developer.log('Invalid age: ${userData['age']}', name: 'AdminFirebaseService');
        return false;
      }

      // Generate a unique document ID first
      final docRef = _firestore.collection('users').doc();
      
      // Build clean data with strict null checking
      final cleanData = <String, dynamic>{
        'uid': docRef.id,
        'displayName': userData['displayName'].toString().trim(),
        'email': email,
        'age': age,
        'location': userData['location'].toString().trim(),
        'gender': userData['gender']?.toString().trim().isNotEmpty == true 
            ? userData['gender'].toString().trim() 
            : 'Prefer not to say',
        'hearingStatus': userData['hearingStatus']?.toString().trim().isNotEmpty == true 
            ? userData['hearingStatus'].toString().trim() 
            : 'Hearing',
        'interests': userData['interests'] is List<String> 
            ? userData['interests'] 
            : (userData['interests'] is List 
                ? List<String>.from(userData['interests']) 
                : <String>[]),
        'isProfileComplete': userData['isProfileComplete'] == true,
        'isActive': true,
        'isVerified': false,
        'isBanned': false,
        'matchCount': 0,
        'postCount': 0,
        'reportCount': 0,
        'photoURL': userData['photoURL']?.toString().trim().isNotEmpty == true 
            ? userData['photoURL'].toString().trim() 
            : '',
      };

      // Add optional fields only if they exist and are not empty
      if (userData['occupation']?.toString().trim().isNotEmpty == true) {
        cleanData['occupation'] = userData['occupation'].toString().trim();
      }
      if (userData['bio']?.toString().trim().isNotEmpty == true) {
        cleanData['bio'] = userData['bio'].toString().trim();
      }

      // Add timestamps without null values
      cleanData['createdAt'] = FieldValue.serverTimestamp();
      cleanData['lastLoginAt'] = FieldValue.serverTimestamp();
      cleanData['updatedAt'] = FieldValue.serverTimestamp();
      
      // Final null check - remove any null values that might have slipped through
      cleanData.removeWhere((key, value) => value == null);
      
      developer.log('Creating user with data: ${cleanData.keys}', name: 'AdminFirebaseService');
      developer.log('Data values: $cleanData', name: 'AdminFirebaseService');
      
      await docRef.set(cleanData);
      return true;
    } catch (e) {
      developer.log('Error creating user: $e', name: 'AdminFirebaseService');
      return false;
    }
  }

  static Future<List<AdminUserProfile>> getAllUsers() async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => AdminUserProfile.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      developer.log('Error getting users: $e', name: 'AdminFirebaseService');
      return [];
    }
  }

  static Future<AdminUserProfile?> getUserById(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return AdminUserProfile.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      developer.log('Error getting user: $e', name: 'AdminFirebaseService');
      return null;
    }
  }

  static Future<bool> updateUser(String userId, Map<String, dynamic> data) async {
    try {
      // Filter out null values to prevent Firebase errors
      final cleanData = <String, dynamic>{};
      for (final entry in data.entries) {
        if (entry.value != null) {
          if (entry.value is String && entry.value.toString().trim().isEmpty) {
            // Skip empty strings
            continue;
          }
          cleanData[entry.key] = entry.value;
        }
      }
      
      cleanData['updatedAt'] = FieldValue.serverTimestamp();
      
      await _firestore.collection('users').doc(userId).update(cleanData);
      return true;
    } catch (e) {
      developer.log('Error updating user: $e', name: 'AdminFirebaseService');
      return false;
    }
  }

  static Future<bool> deleteUser(String userId) async {
    try {
      // Delete user profile
      await _firestore.collection('users').doc(userId).delete();
      
      // Delete user's posts
      final posts = await _firestore
          .collection('posts')
          .where('authorId', isEqualTo: userId)
          .get();
      
      for (var post in posts.docs) {
        await post.reference.delete();
      }
      
      // Delete user's matches
      final matches = await _firestore
          .collection('matches')
          .where('participants', arrayContains: userId)
          .get();
      
      for (var match in matches.docs) {
        await match.reference.delete();
      }
      
      return true;
    } catch (e) {
      developer.log('Error deleting user: $e', name: 'AdminFirebaseService');
      return false;
    }
  }

  static Future<bool> banUser(String userId, String reason) async {
    try {
      final updateData = <String, dynamic>{
        'isActive': false,
        'bannedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      // Only add reason if not null or empty
      if (reason.trim().isNotEmpty) {
        updateData['banReason'] = reason.trim();
      }
      
      await _firestore.collection('users').doc(userId).update(updateData);
      return true;
    } catch (e) {
      developer.log('Error banning user: $e', name: 'AdminFirebaseService');
      return false;
    }
  }

  static Future<bool> unbanUser(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'isActive': true,
        'banReason': FieldValue.delete(),
        'bannedAt': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      developer.log('Error unbanning user: $e', name: 'AdminFirebaseService');
      return false;
    }
  }

  static Future<bool> toggleUserVerification(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'isVerified': true,
        'verifiedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      developer.log('Error toggling user verification: $e', name: 'AdminFirebaseService');
      return false;
    }
  }

  static Future<bool> verifyUser(String userId) async {
    try {
      // Get current user data to check verification status
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) {
        developer.log('User not found: $userId', name: 'AdminFirebaseService');
        return false;
      }
      
      final userData = userDoc.data() as Map<String, dynamic>;
      final currentlyVerified = userData['isVerified'] ?? false;
      
      // Toggle verification status
      final updateData = <String, dynamic>{
        'isVerified': !currentlyVerified,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      if (!currentlyVerified) {
        // Setting verified - add timestamp
        updateData['verifiedAt'] = FieldValue.serverTimestamp();
      } else {
        // Removing verification - delete the field
        updateData['verifiedAt'] = FieldValue.delete();
      }
      
      await _firestore.collection('users').doc(userId).update(updateData);
      return true;
    } catch (e) {
      developer.log('Error toggling user verification: $e', name: 'AdminFirebaseService');
      return false;
    }
  }

  // Match Management
  static Future<List<AdminMatch>> getAllMatches() async {
    try {
      developer.log('Fetching matches from Firestore...', name: 'AdminFirebaseService');
      
      final snapshot = await _firestore
          .collection('matches')
          .orderBy('createdAt', descending: true)
          .get();
      
      developer.log('Found ${snapshot.docs.length} match documents', name: 'AdminFirebaseService');
      
      final matches = <AdminMatch>[];
      
      for (final doc in snapshot.docs) {
        try {
          final data = doc.data();
          developer.log('Processing match ${doc.id}: $data', name: 'AdminFirebaseService');
          
          // Validate required fields
          if (data['user1Id'] == null || data['user2Id'] == null) {
            developer.log('Skipping match ${doc.id}: missing user IDs', name: 'AdminFirebaseService');
            continue;
          }
          
          final match = AdminMatch.fromFirestore(data, doc.id);
          matches.add(match);
        } catch (e) {
          developer.log('Error parsing match ${doc.id}: $e', name: 'AdminFirebaseService');
          continue;
        }
      }
      
      developer.log('Successfully parsed ${matches.length} matches', name: 'AdminFirebaseService');
      return matches;
    } catch (e) {
      developer.log('Error getting matches: $e', name: 'AdminFirebaseService');
      return [];
    }
  }

  static Future<bool> deleteMatch(String matchId) async {
    try {
      await _firestore.collection('matches').doc(matchId).delete();
      return true;
    } catch (e) {
      developer.log('Error deleting match: $e', name: 'AdminFirebaseService');
      return false;
    }
  }


  static Future<bool> moderatePost(String postId, bool isActive) async {
    try {
      await _firestore.collection('posts').doc(postId).update({
        'isActive': isActive,
        'moderatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      developer.log('Error updating post: $e', name: 'AdminFirebaseService');
      return false;
    }
  }

  // Report Management
  static Future<List<AdminReport>> getAllReports() async {
    try {
      final snapshot = await _firestore
          .collection('reports')
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => AdminReport.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      developer.log('Error getting reports: $e', name: 'AdminFirebaseService');
      return [];
    }
  }

  static Future<bool> updateReportStatus(String reportId, String status, 
      {String? adminNotes, String? actionTaken}) async {
    try {
      final updateData = <String, dynamic>{
        'status': status.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      if (adminNotes != null && adminNotes.trim().isNotEmpty) {
        updateData['adminNotes'] = adminNotes.trim();
      }
      
      if (actionTaken != null && actionTaken.trim().isNotEmpty) {
        updateData['actionTaken'] = actionTaken.trim();
      }
      
      await _firestore.collection('reports').doc(reportId).update(updateData);
      return true;
    } catch (e) {
      developer.log('Error updating report status: $e', name: 'AdminFirebaseService');
      return false;
    }
  }

  // Post management methods
  static Future<List<AdminPost>> getAllPosts() async {
    try {
      final snapshot = await _firestore
          .collection('community_posts')
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => AdminPost.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      developer.log('Error getting posts: $e', name: 'AdminFirebaseService');
      return [];
    }
  }

  static Future<bool> createPost(Map<String, dynamic> postData) async {
    try {
      // Filter out null values to prevent Firebase errors
      final cleanData = <String, dynamic>{};
      for (final entry in postData.entries) {
        if (entry.value != null && entry.value.toString().isNotEmpty) {
          cleanData[entry.key] = entry.value;
        }
      }
      
      await _firestore.collection('community_posts').add({
        ...cleanData,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'likesCount': 0,
        'commentsCount': 0,
        'isReported': false,
      });
      return true;
    } catch (e) {
      developer.log('Error creating post: $e', name: 'AdminFirebaseService');
      return false;
    }
  }

  static Future<bool> updatePost(String postId, Map<String, dynamic> updates) async {
    try {
      // Filter out null values to prevent Firebase errors
      final cleanUpdates = <String, dynamic>{};
      for (final entry in updates.entries) {
        if (entry.value != null && entry.value.toString().isNotEmpty) {
          cleanUpdates[entry.key] = entry.value;
        }
      }
      
      await _firestore.collection('community_posts').doc(postId).update({
        ...cleanUpdates,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      developer.log('Error updating post: $e', name: 'AdminFirebaseService');
      return false;
    }
  }

  static Future<bool> deletePost(String postId) async {
    try {
      await _firestore.collection('community_posts').doc(postId).delete();
      return true;
    } catch (e) {
      developer.log('Error deleting post: $e', name: 'AdminFirebaseService');
      return false;
    }
  }

  // Analytics methods - optimized for performance
  static Future<AdminAnalytics> getAnalytics() async {
    try {
      // Use parallel queries for better performance
      final futures = await Future.wait([
        _getUsersCount(),
        _getMatchesCount(), 
        _getPostsCount(),
        _getReportsCount(),
      ]);

      // Ensure all values are non-null integers
      final usersData = futures[0];
      final matchesData = futures[1];
      final postsData = futures[2];
      final reportsData = futures[3];

      return AdminAnalytics(
        totalUsers: usersData['total'] ?? 0,
        activeUsers: usersData['active'] ?? 0,
        newUsersToday: usersData['newToday'] ?? 0,
        verifiedUsers: usersData['verified'] ?? 0,
        totalMatches: matchesData['total'] ?? 0,
        totalPosts: postsData['total'] ?? 0,
        pendingReports: reportsData['pending'] ?? 0,
        usersByGender: const <String, int>{},
        usersByHearingStatus: const <String, int>{},
        usersByLocation: const <String, int>{},
      );
    } catch (e) {
      developer.log('Error getting analytics: $e', name: 'AdminFirebaseService');
      return AdminAnalytics(
        totalUsers: 0,
        activeUsers: 0,
        newUsersToday: 0,
        totalMatches: 0,
        totalPosts: 0,
        pendingReports: 0,
        verifiedUsers: 0,
        usersByGender: const <String, int>{},
        usersByHearingStatus: const <String, int>{},
        usersByLocation: const <String, int>{},
      );
    }
  }

  static Future<Map<String, int>> _getUsersCount() async {
    try {
      // Use limit to reduce data transfer
      final usersSnapshot = await _firestore
          .collection('users')
          .limit(1000)
          .get();
      
      int total = 0;
      int active = 0;
      int newToday = 0;
      int verified = 0;
      
      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      
      for (final doc in usersSnapshot.docs) {
        total++;
        final data = doc.data();
        
        // Check verified status
        if (data['isVerified'] == true) verified++;
        
        // Check active users (safe null handling)
        final lastLogin = data['lastLoginAt'] as Timestamp?;
        if (lastLogin != null && lastLogin.toDate().isAfter(thirtyDaysAgo)) {
          active++;
        }
        
        // Check new users today (safe null handling)
        final createdAt = data['createdAt'] as Timestamp?;
        if (createdAt != null && createdAt.toDate().isAfter(startOfDay)) {
          newToday++;
        }
      }
      
      return {
        'total': total,
        'active': active,
        'newToday': newToday,
        'verified': verified,
      };
    } catch (e) {
      developer.log('Error getting users count: $e', name: 'AdminFirebaseService');
      return {'total': 0, 'active': 0, 'newToday': 0, 'verified': 0};
    }
  }

  static Future<Map<String, int>> _getMatchesCount() async {
    try {
      final snapshot = await _firestore
          .collection('matches')
          .limit(1000)
          .get();
      return {'total': snapshot.docs.length};
    } catch (e) {
      developer.log('Error getting matches count: $e', name: 'AdminFirebaseService');
      return {'total': 0};
    }
  }

  static Future<Map<String, int>> _getPostsCount() async {
    try {
      final snapshot = await _firestore
          .collection('community_posts')
          .limit(1000)
          .get();
      return {'total': snapshot.docs.length};
    } catch (e) {
      developer.log('Error getting posts count: $e', name: 'AdminFirebaseService');
      return {'total': 0};
    }
  }

  static Future<Map<String, int>> _getReportsCount() async {
    try {
      final snapshot = await _firestore
          .collection('reports')
          .where('status', isEqualTo: 'pending')
          .limit(1000)
          .get();
      return {'pending': snapshot.docs.length};
    } catch (e) {
      developer.log('Error getting reports count: $e', name: 'AdminFirebaseService');
      return {'pending': 0};
    }
  }

  // Recent activity method with null safety
  static Future<List<AdminUserProfile>> getRecentActivity() async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .orderBy('createdAt', descending: true)
          .limit(10)
          .get();
      
      return snapshot.docs
          .where((doc) => doc.data().isNotEmpty) // Filter out empty documents
          .map((doc) {
            try {
              return AdminUserProfile.fromFirestore(doc.data(), doc.id);
            } catch (e) {
              developer.log('Error parsing user profile ${doc.id}: $e', name: 'AdminFirebaseService');
              return null;
            }
          })
          .where((profile) => profile != null)
          .cast<AdminUserProfile>()
          .toList();
    } catch (e) {
      developer.log('Error getting recent activity: $e', name: 'AdminFirebaseService');
      return [];
    }
  }
  
}
