import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';

class MatchService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  // Get current user's preferences
  Future<Map<String, dynamic>?> getUserPreferences(String userId) async {
    try {
      final doc = await _firestore.collection('user_preferences').doc(userId).get();
      return doc.data();
    } catch (e) {
      debugPrint('Error getting user preferences: $e');
      return null;
    }
  }

  // Update user preferences
  Future<void> updateUserPreferences(String userId, Map<String, dynamic> preferences) async {
    try {
      await _firestore.collection('user_preferences').doc(userId).set(preferences, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error updating preferences: $e');
      rethrow;
    }
  }

  // Get discoverable profiles based on preferences
  Stream<List<UserProfile>> getDiscoverableProfiles({
    int? maxDistance,
    int? minAge,
    int? maxAge,
    String? gender,
    List<String>? hearingStatuses,
  }) {
    final currentUser = _auth.currentUser;
    
    if (currentUser == null) {
      debugPrint('❌ No current user found for getDiscoverableProfiles');
      // Return sample data for testing when no user is authenticated
      return Stream.value(_createSampleProfiles());
    }

    debugPrint('🔍 Getting discoverable profiles for user: ${currentUser.uid}');

    try {
      // Query for profiles with isProfileComplete = true
      Query query = _firestore.collection('users')
          .where('isProfileComplete', isEqualTo: true)
          .limit(50);

      return query.snapshots().asyncMap((snapshot) async {
        debugPrint('📊 Found ${snapshot.docs.length} total users in database');
        // Get user's liked/skipped profiles to filter them out
        final likesDoc = await _firestore.collection('likes').doc(currentUser.uid).get();
        final likedUsers = <String>[];
        final skippedUsers = <String>[];
        
        if (likesDoc.exists) {
          final data = likesDoc.data();
          if (data != null) {
            likedUsers.addAll(List<String>.from(data['likedUsers'] ?? []));
            skippedUsers.addAll(List<String>.from(data['skippedUsers'] ?? []));
          }
        }
        
        final allInteractedUsers = {...likedUsers, ...skippedUsers};
        debugPrint('🚫 Filtering out ${allInteractedUsers.length} already interacted users');
        
        final profiles = <UserProfile>[];
        
        for (final doc in snapshot.docs) {
          // Skip current user and already liked users
          if (doc.id == currentUser.uid) continue;
          if (allInteractedUsers.contains(doc.id)) continue;

          try {
            final data = doc.data() as Map<String, dynamic>?;
            if (data == null) {
              debugPrint('❌ No data found for document: ${doc.id}');
              continue;
            }

            // Reduced logging for performance
            
            final profile = UserProfile.fromFirestore(data, doc.id);
            
            // Apply client-side filtering
            if (minAge != null && profile.age < minAge) continue;
            if (maxAge != null && profile.age > maxAge) continue;
            if (gender != null && gender.isNotEmpty && gender != 'Any' && profile.gender != gender) continue;
            if (hearingStatuses != null && hearingStatuses.isNotEmpty && !hearingStatuses.contains(profile.hearingStatus)) continue;
            
            // Apply distance filter if specified and location data is available
            if (maxDistance != null && profile.latitude != null && profile.longitude != null) {
              final distance = await _calculateDistance(currentUser.uid, doc.id);
              if (distance != null && distance > maxDistance) continue;
            }
            
            profiles.add(profile);
            
          } catch (e) {
            debugPrint('❌ Error processing profile ${doc.id}: $e');
            continue;
          }
        }
        
        
        debugPrint('✅ Returning ${profiles.length} discoverable profiles');
        
        // If no profiles found, add sample data for testing
        if (profiles.isEmpty) {
          debugPrint('📝 No real profiles found, returning sample data');
          return _createSampleProfiles();
        }
        
        return profiles;
      });
    } catch (e) {
      debugPrint('❌ Error in getDiscoverableProfiles: $e');
      // Return sample data for testing
      return Stream.value(_createSampleProfiles());
    }
  }

  // Create sample profiles for testing
  List<UserProfile> _createSampleProfiles() {
    debugPrint('🧪 Creating sample profiles for testing');
    return [
      UserProfile(
        uid: 'sample_1',
        email: 'nadee@example.com',
        displayName: 'Nadee Silva',
        photoURL: '',
        age: 28,
        location: 'Colombo, Sri Lanka',
        bio: 'Love traveling and meeting new people. Looking for someone genuine and caring.',
        occupation: 'Software Engineer',
        interests: ['Technology', 'Travel', 'Photography', 'Music'],
        gender: 'Female',
        hearingStatus: 'Hard of Hearing',
        isProfileComplete: true,
        latitude: 6.9271,
        longitude: 79.8612,
      ),
      UserProfile(
        uid: 'sample_2',
        email: 'kasun@example.com',
        displayName: 'Kasun Perera',
        photoURL: '',
        age: 32,
        location: 'Kandy, Sri Lanka',
        bio: 'Artist and nature lover. Passionate about creating meaningful connections.',
        occupation: 'Graphic Designer',
        interests: ['Art', 'Nature', 'Hiking', 'Reading'],
        gender: 'Male',
        hearingStatus: 'Deaf',
        isProfileComplete: true,
        latitude: 7.2906,
        longitude: 80.6337,
      ),
      UserProfile(
        uid: 'sample_3',
        email: 'priya@example.com',
        displayName: 'Priya Rajesh',
        photoURL: '',
        age: 26,
        location: 'Jaffna, Sri Lanka',
        bio: 'Teacher who loves helping others. Looking for someone with a kind heart.',
        occupation: 'Teacher',
        interests: ['Education', 'Books', 'Cooking', 'Dancing'],
        gender: 'Female',
        hearingStatus: 'Cochlear Implant User',
        isProfileComplete: true,
        latitude: 9.6615,
        longitude: 80.0255,
      ),
      UserProfile(
        uid: 'sample_4',
        email: 'saman@example.com',
        displayName: 'Saman Fernando',
        photoURL: '',
        age: 35,
        location: 'Galle, Sri Lanka',
        bio: 'Business owner with a passion for life. Seeking a genuine partnership.',
        occupation: 'Business Owner',
        interests: ['Business', 'Sports', 'Movies', 'Travel'],
        gender: 'Male',
        hearingStatus: 'Hard of Hearing',
        isProfileComplete: true,
        latitude: 6.0329,
        longitude: 80.2168,
      ),
      UserProfile(
        uid: 'sample_5',
        email: 'dilani@example.com',
        displayName: 'Dilani Wickramasinghe',
        photoURL: '',
        age: 29,
        location: 'Negombo, Sri Lanka',
        bio: 'Healthcare professional who cares deeply about helping others.',
        occupation: 'Nurse',
        interests: ['Healthcare', 'Fitness', 'Yoga', 'Meditation'],
        gender: 'Female',
        hearingStatus: 'Hearing',
        isProfileComplete: true,
        latitude: 7.2083,
        longitude: 79.8358,
      ),
      UserProfile(
        uid: 'sample_6',
        email: 'ravi@example.com',
        displayName: 'Ravi Kumar',
        photoURL: '',
        age: 31,
        location: 'Batticaloa, Sri Lanka',
        bio: 'Engineer with a love for innovation and technology.',
        occupation: 'Civil Engineer',
        interests: ['Engineering', 'Technology', 'Cricket', 'Music'],
        gender: 'Male',
        hearingStatus: 'Deaf',
        isProfileComplete: true,
        latitude: 7.7102,
        longitude: 81.7088,
      ),
    ];
  }

  // Like a user
  Future<bool> likeUser(String likedUserId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      debugPrint('❌ No current user found for likeUser');
      throw Exception('User must be authenticated to like profiles');
    }

    debugPrint('👍 Liking user: $likedUserId by ${currentUser.uid}');

    try {
      // Use transaction for better consistency with retry logic
      int retryCount = 0;
      const maxRetries = 3;
      
      while (retryCount < maxRetries) {
        try {
          return await _firestore.runTransaction<bool>((transaction) async {
            // Get current user's likes document
            final likeRef = _firestore.collection('likes').doc(currentUser.uid);
            final likeDoc = await transaction.get(likeRef);
            
            // Get other user's likes to check for match
            final otherUserLikesRef = _firestore.collection('likes').doc(likedUserId);
            final otherUserLikesDoc = await transaction.get(otherUserLikesRef);
            
            // Update current user's likes
            final currentLikes = List<String>.from(likeDoc.data()?['likedUsers'] ?? []);
            if (!currentLikes.contains(likedUserId)) {
              currentLikes.add(likedUserId);
              
              transaction.set(likeRef, {
                'likedUsers': currentLikes,
                'updatedAt': FieldValue.serverTimestamp(),
                'uid': currentUser.uid,
              }, SetOptions(merge: true));
            }
            
            // Check for match
            final otherUserLikedUsers = List<String>.from(otherUserLikesDoc.data()?['likedUsers'] ?? []);
            bool isMatch = otherUserLikedUsers.contains(currentUser.uid);
            
            debugPrint('💕 Is match: $isMatch');
            
            if (isMatch) {
              final matchId = _generateMatchId(currentUser.uid, likedUserId);
              final matchRef = _firestore.collection('matches').doc(matchId);
              
              transaction.set(matchRef, {
                'users': [currentUser.uid, likedUserId],
                'createdAt': FieldValue.serverTimestamp(),
                'isActive': true,
                'matchId': matchId,
              });
              debugPrint('✅ Creating match: $matchId');
            }
            
            return isMatch;
          });
        } catch (e) {
          retryCount++;
          if (retryCount >= maxRetries) {
            rethrow;
          }
          debugPrint('⚠️ Retrying like operation (attempt $retryCount)');
          await Future.delayed(Duration(milliseconds: 500 * retryCount));
        }
      }
      
      return false; // Should never reach here
    } catch (e) {
      debugPrint('❌ Error liking user after retries: $e');
      rethrow;
    }
  }

  // Super like a user
  Future<bool> superLikeUser(String likedUserId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      debugPrint('❌ No current user found for superLikeUser');
      throw Exception('User must be authenticated to super like profiles');
    }


    try {
      final batch = _firestore.batch();
      
      // Add to current user's super likes
      final likeRef = _firestore.collection('likes').doc(currentUser.uid);
      batch.set(likeRef, {
        'superLikedUsers': FieldValue.arrayUnion([likedUserId]),
        'likedUsers': FieldValue.arrayUnion([likedUserId]),
        'updatedAt': FieldValue.serverTimestamp(),
        'uid': currentUser.uid,
      }, SetOptions(merge: true));

      // Notify the liked user about super like
      final notificationRef = _firestore.collection('notifications').doc();
      batch.set(notificationRef, {
        'userId': likedUserId,
        'fromUserId': currentUser.uid,
        'type': 'super_like',
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
      });

      // Check for match
      final otherUserLikes = await _firestore.collection('likes').doc(likedUserId).get();
      final otherUserLikedUsers = List<String>.from(otherUserLikes.data()?['likedUsers'] ?? []);
      
      bool isMatch = otherUserLikedUsers.contains(currentUser.uid);
      debugPrint('Is super match: $isMatch');
      
      if (isMatch) {
        final matchId = _generateMatchId(currentUser.uid, likedUserId);
        final matchRef = _firestore.collection('matches').doc(matchId);
        batch.set(matchRef, {
          'users': [currentUser.uid, likedUserId],
          'createdAt': FieldValue.serverTimestamp(),
          'isActive': true,
          'isSuperMatch': true,
          'matchId': matchId,
        });
        debugPrint('Creating super match: $matchId');
      }

      await batch.commit();
      debugPrint('Super like operation completed successfully');
      return isMatch;
    } catch (e) {
      debugPrint('Error super liking user: $e');
      rethrow;
    }
  }

  Future<void> skipUser(String skippedUserId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      debugPrint('❌ No current user found for skipUser');
      return;
    }

    debugPrint('👎 Skipping user: $skippedUserId');

    try {
      await _firestore.runTransaction((transaction) async {
        // Add to skipped users collection
        final skippedRef = _firestore
            .collection('user_interactions')
            .doc(currentUser.uid)
            .collection('skipped')
            .doc(skippedUserId);

        transaction.set(skippedRef, {
          'skippedAt': FieldValue.serverTimestamp(),
          'skippedUserId': skippedUserId,
        });

        debugPrint('✅ Successfully skipped user: $skippedUserId');
      });
      debugPrint('✅ Skip operation completed successfully');
    } catch (e) {
      debugPrint('❌ Error skipping user: $e');
      rethrow;
    }
  }

  // Skip/Pass a profile (alias for skipUser)
  Future<void> skipProfile(String profileId) async {
    return skipUser(profileId);
  }

  // Super like a profile
  Future<void> superLikeProfile(String likedUserId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      debugPrint('❌ No current user found for superLikeProfile');
      return;
    }

    debugPrint('⭐ Super liking user: $likedUserId');

    try {
      await _firestore.runTransaction((transaction) async {
        // Add to super likes collection
        final superLikeRef = _firestore
            .collection('user_interactions')
            .doc(currentUser.uid)
            .collection('super_likes')
            .doc(likedUserId);

        transaction.set(superLikeRef, {
          'superLikedAt': FieldValue.serverTimestamp(),
          'superLikedUserId': likedUserId,
        });

        // Also add to regular likes for matching logic
        final likeRef = _firestore
            .collection('user_interactions')
            .doc(currentUser.uid)
            .collection('likes')
            .doc(likedUserId);

        transaction.set(likeRef, {
          'likedAt': FieldValue.serverTimestamp(),
          'likedUserId': likedUserId,
          'isSuperLike': true,
        });

        // Check for mutual like and create match if exists
        final mutualLikeRef = _firestore
            .collection('user_interactions')
            .doc(likedUserId)
            .collection('likes')
            .doc(currentUser.uid);

        final mutualLikeDoc = await transaction.get(mutualLikeRef);
        
        if (mutualLikeDoc.exists) {
          // Create match
          final matchId = '${currentUser.uid}_$likedUserId';
          final matchRef = _firestore.collection('matches').doc(matchId);
          
          transaction.set(matchRef, {
            'users': [currentUser.uid, likedUserId],
            'createdAt': FieldValue.serverTimestamp(),
            'lastMessageAt': null,
            'isSuperLikeMatch': true,
          });

          debugPrint('🎉 Super like match created: $matchId');
        }

        debugPrint('✅ Successfully super liked user: $likedUserId');
      });
    } catch (e) {
      debugPrint('❌ Error super liking user: $e');
      rethrow;
    }
  }

  // Get user's matches
  Stream<List<Map<String, dynamic>>> getUserMatches() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value([]);

    return _firestore
        .collection('matches')
        .where('users', arrayContains: currentUser.uid)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
      final matches = <Map<String, dynamic>>[];
      
      for (final doc in snapshot.docs) {
        final matchData = doc.data();
        final users = List<String>.from(matchData['users']);
        final otherUserId = users.firstWhere((id) => id != currentUser.uid);
        
        // Get other user's profile
        final userDoc = await _firestore.collection('users').doc(otherUserId).get();
        if (userDoc.exists) {
          final userProfile = UserProfile.fromFirestore(userDoc.data()!, otherUserId);
          matches.add({
            'matchId': doc.id,
            'profile': userProfile,
            'createdAt': matchData['createdAt'],
            'isSuperMatch': matchData['isSuperMatch'] ?? false,
          });
        }
      }
      
      return matches;
    });
  }

  // Get liked profiles for current user
  Stream<List<UserProfile>> getLikedProfiles() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value([]);

    return _firestore
        .collection('likes')
        .doc(currentUser.uid)
        .snapshots()
        .asyncMap((doc) async {
      if (!doc.exists) return <UserProfile>[];

      final data = doc.data() as Map<String, dynamic>;
      final likedUserIds = List<String>.from(data['likedUsers'] ?? []);

      final profiles = <UserProfile>[];
      for (final userId in likedUserIds) {
        try {
          final userDoc = await _firestore.collection('users').doc(userId).get();
          if (userDoc.exists) {
            final profile = UserProfile.fromFirestore(userDoc.data()!, userId);
            profiles.add(profile);
          }
        } catch (e) {
          debugPrint('Error fetching liked profile $userId: $e');
        }
      }

      return profiles;
    });
  }


  // Get matches for the current user
  Stream<List<UserProfile>> getMatches() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('matches')
        .where('users', arrayContains: currentUser.uid)
        .snapshots()
        .asyncMap((snapshot) async {
      List<UserProfile> matches = [];
      
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final users = List<String>.from(data['users'] ?? []);
        
        // Get the other user's ID
        final otherUserId = users.firstWhere(
          (id) => id != currentUser.uid,
          orElse: () => '',
        );
        
        if (otherUserId.isNotEmpty) {
          try {
            final userDoc = await _firestore.collection('users').doc(otherUserId).get();
            if (userDoc.exists) {
              matches.add(UserProfile.fromFirestore(userDoc.data()!, otherUserId));
            }
          } catch (e) {
            debugPrint('Error fetching match user: $e');
          }
        }
      }
      
      // If no real matches, return sample data for testing
      if (matches.isEmpty) {
        matches = _getSampleMatches();
      }
      
      return matches;
    });
  }

  // Sample matches for testing
  List<UserProfile> _getSampleMatches() {
    return [
      UserProfile(
        uid: 'match_1',
        email: 'sarah@example.com',
        displayName: 'Sarah Fernando',
        age: 26,
        gender: 'Female',
        location: 'Colombo, Sri Lanka',
        bio: 'Love dancing and exploring new places. Looking for someone genuine and caring.',
        interests: ['Dancing', 'Travel', 'Photography', 'Music'],
        hearingStatus: 'Hard of Hearing',
        occupation: 'Graphic Designer',
        photoURL: '',
        isProfileComplete: true,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        latitude: 6.9271,
        longitude: 79.8612,
      ),
      UserProfile(
        uid: 'match_2',
        email: 'mike@example.com',
        displayName: 'Michael Silva',
        age: 29,
        gender: 'Male',
        location: 'Kandy, Sri Lanka',
        bio: 'Software engineer who loves hiking and cooking. Always up for new adventures!',
        interests: ['Technology', 'Hiking', 'Cooking', 'Gaming'],
        hearingStatus: 'Deaf',
        occupation: 'Software Engineer',
        photoURL: '',
        isProfileComplete: true,
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        latitude: 7.2906,
        longitude: 80.6337,
      ),
      UserProfile(
        uid: 'match_3',
        email: 'priya@example.com',
        displayName: 'Priya Rajesh',
        age: 24,
        gender: 'Female',
        location: 'Galle, Sri Lanka',
        bio: 'Art teacher passionate about creativity and community. Love helping others grow.',
        interests: ['Art', 'Teaching', 'Community Work', 'Reading'],
        hearingStatus: 'Hearing',
        occupation: 'Art Teacher',
        photoURL: '',
        isProfileComplete: true,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        latitude: 6.0329,
        longitude: 80.2168,
      ),
      UserProfile(
        uid: 'match_4',
        email: 'amal@example.com',
        displayName: 'Amal Perera',
        age: 31,
        gender: 'Male',
        location: 'Negombo, Sri Lanka',
        bio: 'Doctor who believes in making a difference. Looking for a meaningful connection.',
        interests: ['Medicine', 'Sports', 'Volunteering', 'Movies'],
        hearingStatus: 'Cochlear Implant User',
        occupation: 'Doctor',
        photoURL: '',
        isProfileComplete: true,
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        latitude: 7.2083,
        longitude: 79.8358,
      ),
      UserProfile(
        uid: 'match_5',
        email: 'nisha@example.com',
        displayName: 'Nisha Wickramasinghe',
        age: 27,
        gender: 'Female',
        location: 'Jaffna, Sri Lanka',
        bio: 'Entrepreneur with a passion for innovation. Love meeting like-minded people.',
        interests: ['Business', 'Innovation', 'Travel', 'Fitness'],
        hearingStatus: 'Hard of Hearing',
        occupation: 'Entrepreneur',
        photoURL: '',
        isProfileComplete: true,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        latitude: 9.6615,
        longitude: 80.0255,
      ),
      UserProfile(
        uid: 'match_6',
        email: 'rohan@example.com',
        displayName: 'Rohan Kumar',
        age: 33,
        gender: 'Male',
        location: 'Batticaloa, Sri Lanka',
        bio: 'Engineer who loves solving problems. Seeking someone who shares my values.',
        interests: ['Engineering', 'Problem Solving', 'Cricket', 'Photography'],
        hearingStatus: 'Deaf',
        occupation: 'Civil Engineer',
        photoURL: '',
        isProfileComplete: true,
        createdAt: DateTime.now().subtract(const Duration(days: 12)),
        latitude: 7.7102,
        longitude: 81.7088,
      ),
    ];
  }

  // Get liked users list
  Stream<List<UserProfile>> getLikedUsers() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value([]);

    return _firestore
        .collection('likes')
        .doc(currentUser.uid)
        .snapshots()
        .asyncMap((snapshot) async {
      if (!snapshot.exists) return <UserProfile>[];
      
      final likedUserIds = List<String>.from(snapshot.data()?['likedUsers'] ?? []);
      final profiles = <UserProfile>[];
      
      for (final userId in likedUserIds) {
        final userDoc = await _firestore.collection('users').doc(userId).get();
        if (userDoc.exists) {
          profiles.add(UserProfile.fromFirestore(userDoc.data()!, userId));
        }
      }
      
      return profiles;
    });
  }

  // Private helper methods

  Future<double?> _calculateDistance(String userId1, String userId2) async {
    try {
      final user1Doc = await _firestore.collection('users').doc(userId1).get();
      final user2Doc = await _firestore.collection('users').doc(userId2).get();
      final user1Data = user1Doc.data();
      final user2Data = user2Doc.data();
      
      if (user1Data?['latitude'] != null && user1Data?['longitude'] != null &&
          user2Data?['latitude'] != null && user2Data?['longitude'] != null) {
        
        return Geolocator.distanceBetween(
          user1Data!['latitude'],
          user1Data['longitude'],
          user2Data!['latitude'],
          user2Data['longitude'],
        ) / 1000; // Convert to kilometers
      }
      
      return null;
    } catch (e) {
      return null;
    }
  }

  String _generateMatchId(String userId1, String userId2) {
    final sortedIds = [userId1, userId2]..sort();
    return '${sortedIds[0]}_${sortedIds[1]}';
  }

  // Get user location with better error handling
  Future<Position?> getUserLocation() async {
    try {
      debugPrint('Loading user location...');
      
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('Location services are disabled.');
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint('Location permissions are denied');
          return null;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        debugPrint('Location permissions are permanently denied, we cannot request permissions.');
        return null;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low, // Use low accuracy for better compatibility
        timeLimit: const Duration(seconds: 15), // Increase timeout
      );
      
      debugPrint('Got location: ${position.latitude}, ${position.longitude}');
      return position;
    } catch (e) {
      debugPrint('Error getting location: $e');
      // Return a default location for development/testing
      if (kDebugMode) {
        debugPrint('Using default location for development');
        return Position(
          latitude: 6.9271, // Colombo, Sri Lanka
          longitude: 79.8612,
          timestamp: DateTime.now(),
          accuracy: 100.0,
          altitude: 0.0,
          heading: 0.0,
          speed: 0.0,
          speedAccuracy: 0.0,
          altitudeAccuracy: 0.0,
          headingAccuracy: 0.0,
        );
      }
      return null;
    }
  }

  // Get current user location and update profile
  Future<void> updateUserLocation() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    try {
      final position = await getUserLocation();
      if (position != null) {
        // Use set with merge to create document if it doesn't exist
        await _firestore.collection('users').doc(currentUser.uid).set({
          'latitude': position.latitude,
          'longitude': position.longitude,
          'locationUpdatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        debugPrint('Location updated successfully for user: ${currentUser.uid}');
      }
    } catch (e) {
      debugPrint('Error updating location: $e');
      // Don't rethrow to prevent app crashes
    }
  }
}
