import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class SampleDataService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> populateSampleUsers() async {
    if (kDebugMode) {
      debugPrint('Populating sample users...');
    }

    final sampleUsers = [
      {
        'uid': 'sample_user_1',
        'email': 'nadee@example.com',
        'displayName': 'Nadee Silva',
        'photoURL': '',
        'age': 28,
        'location': 'Colombo, Sri Lanka',
        'bio': 'I love reading books and exploring new places. Looking for someone who shares my passion for adventure and meaningful conversations.',
        'occupation': 'Software Engineer',
        'interests': ['Reading', 'Travel', 'Photography', 'Cooking', 'Music'],
        'gender': 'Female',
        'hearingStatus': 'Hard of hearing',
        'isProfileComplete': true,
        'latitude': 6.9271,
        'longitude': 79.8612,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp()
      },
      {
        'uid': 'sample_user_2',
        'email': 'kasun@example.com',
        'displayName': 'Kasun Perera',
        'photoURL': '',
        'age': 32,
        'location': 'Kandy, Sri Lanka',
        'bio': 'Teacher by profession, artist by passion. I believe in the power of communication beyond words and love creating beautiful moments.',
        'occupation': 'Teacher',
        'interests': ['Art', 'Teaching', 'Nature', 'Sign Language', 'Movies'],
        'gender': 'Male',
        'hearingStatus': 'Deaf',
        'isProfileComplete': true,
        'latitude': 7.2906,
        'longitude': 80.6337,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp()
      },
      {
        'uid': 'sample_user_3',
        'email': 'priya@example.com',
        'displayName': 'Priya Rajapaksha',
        'photoURL': '',
        'age': 26,
        'location': 'Galle, Sri Lanka',
        'bio': 'Graphic designer who loves colors and creativity. I enjoy beach walks and am looking for someone to share life\'s beautiful moments with.',
        'occupation': 'Graphic Designer',
        'interests': ['Design', 'Beach', 'Yoga', 'Dancing', 'Coffee'],
        'gender': 'Female',
        'hearingStatus': 'Cochlear implant user',
        'isProfileComplete': true,
        'latitude': 6.0535,
        'longitude': 80.2210,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp()
      },
      {
        'uid': 'sample_user_4',
        'email': 'saman@example.com',
        'displayName': 'Saman Fernando',
        'photoURL': '',
        'age': 30,
        'location': 'Negombo, Sri Lanka',
        'bio': 'Entrepreneur with a passion for innovation. I love trying new cuisines and meeting new people. Family is very important to me.',
        'occupation': 'Business Owner',
        'interests': ['Business', 'Food', 'Family', 'Technology', 'Sports'],
        'gender': 'Male',
        'hearingStatus': 'Hard of hearing',
        'isProfileComplete': true,
        'latitude': 7.2083,
        'longitude': 79.8358,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp()
      },
      {
        'uid': 'sample_user_5',
        'email': 'dilani@example.com',
        'displayName': 'Dilani Wickramasinghe',
        'photoURL': '',
        'age': 29,
        'location': 'Matara, Sri Lanka',
        'bio': 'Nurse who cares deeply about helping others. I enjoy gardening and believe in building strong, supportive relationships.',
        'occupation': 'Nurse',
        'interests': ['Healthcare', 'Gardening', 'Volunteering', 'Reading', 'Meditation'],
        'gender': 'Female',
        'hearingStatus': 'Hearing',
        'isProfileComplete': true,
        'latitude': 5.9549,
        'longitude': 80.5550,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp()
      },
      {
        'uid': 'sample_user_6',
        'email': 'ravi@example.com',
        'displayName': 'Ravi Jayawardena',
        'photoURL': '',
        'age': 35,
        'location': 'Jaffna, Sri Lanka',
        'bio': 'Accountant with a love for numbers and precision. I enjoy cricket and spending time with family. Looking for a life partner who values honesty.',
        'occupation': 'Accountant',
        'interests': ['Cricket', 'Finance', 'Family Time', 'Movies', 'Travel'],
        'gender': 'Male',
        'hearingStatus': 'Deaf',
        'isProfileComplete': true,
        'latitude': 9.6615,
        'longitude': 80.0255,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp()
      },
      {
        'uid': 'sample_user_7',
        'email': 'maya@example.com',
        'displayName': 'Maya Gunasekara',
        'photoURL': '',
        'age': 27,
        'location': 'Anuradhapura, Sri Lanka',
        'bio': 'Veterinarian who loves animals and nature. I believe in kindness and compassion. Looking for someone who shares my love for animals.',
        'occupation': 'Veterinarian',
        'interests': ['Animals', 'Nature', 'Hiking', 'Photography', 'Volunteering'],
        'gender': 'Female',
        'hearingStatus': 'Hard of hearing',
        'isProfileComplete': true,
        'latitude': 8.3114,
        'longitude': 80.4037,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp()
      },
      {
        'uid': 'sample_user_8',
        'email': 'chaminda@example.com',
        'displayName': 'Chaminda Rathnayake',
        'photoURL': '',
        'age': 33,
        'location': 'Kurunegala, Sri Lanka',
        'bio': 'Mechanic who loves working with hands and fixing things. I enjoy fishing and outdoor activities. Family traditions are important to me.',
        'occupation': 'Mechanic',
        'interests': ['Mechanics', 'Fishing', 'Outdoors', 'Family', 'Music'],
        'gender': 'Male',
        'hearingStatus': 'Cochlear implant user',
        'isProfileComplete': true,
        'latitude': 7.4863,
        'longitude': 80.3647,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp()
      }
    ];

    try {
      final batch = _firestore.batch();
      
      for (final userData in sampleUsers) {
        final userRef = _firestore.collection('users').doc(userData['uid'] as String);
        
        // Check if user already exists
        final doc = await userRef.get();
        if (!doc.exists) {
          batch.set(userRef, userData);
        }
      }
      
      await batch.commit();
      
      if (kDebugMode) {
        debugPrint('Sample users populated successfully!');
      }
      
      // Also create some sample interactions
      await _createSampleInteractions();
      
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error populating sample users: $e');
      }
      rethrow;
    }
  }

  Future<void> _createSampleInteractions() async {
    try {
      // Create some likes
      final likesData = [
        {
          'uid': 'sample_user_1',
          'likedUsers': ['sample_user_2', 'sample_user_4'],
          'superLikedUsers': ['sample_user_2'],
          'skippedUsers': ['sample_user_6'],
          'updatedAt': FieldValue.serverTimestamp()
        },
        {
          'uid': 'sample_user_2',
          'likedUsers': ['sample_user_1', 'sample_user_3', 'sample_user_7'],
          'superLikedUsers': <String>[],
          'skippedUsers': ['sample_user_8'],
          'updatedAt': FieldValue.serverTimestamp()
        },
        {
          'uid': 'sample_user_3',
          'likedUsers': ['sample_user_4', 'sample_user_5'],
          'superLikedUsers': ['sample_user_4'],
          'skippedUsers': ['sample_user_1'],
          'updatedAt': FieldValue.serverTimestamp()
        }
      ];
      
      final likesBatch = _firestore.batch();
      for (final like in likesData) {
        final likesRef = _firestore.collection('likes').doc(like['uid'] as String);
        final doc = await likesRef.get();
        if (!doc.exists) {
          likesBatch.set(likesRef, like);
        }
      }
      await likesBatch.commit();
      
      // Create matches (mutual likes)
      final matchesData = [
        {
          'users': ['sample_user_1', 'sample_user_2'],
          'createdAt': FieldValue.serverTimestamp(),
          'isActive': true,
          'isSuperMatch': true
        }
      ];
      
      final matchesBatch = _firestore.batch();
      for (final match in matchesData) {
        final users = match['users'] as List<String>;
        users.sort();
        final matchId = '${users[0]}_${users[1]}';
        final matchRef = _firestore.collection('matches').doc(matchId);
        
        final doc = await matchRef.get();
        if (!doc.exists) {
          matchesBatch.set(matchRef, match);
        }
      }
      await matchesBatch.commit();
      
      if (kDebugMode) {
        debugPrint('Sample interactions created successfully!');
      }
      
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error creating sample interactions: $e');
      }
    }
  }

  Future<void> clearSampleData() async {
    try {
      final batch = _firestore.batch();
      
      // Delete sample users
      for (int i = 1; i <= 8; i++) {
        final userRef = _firestore.collection('users').doc('sample_user_$i');
        batch.delete(userRef);
        
        final likesRef = _firestore.collection('likes').doc('sample_user_$i');
        batch.delete(likesRef);
      }
      
      // Delete sample matches
      final matchRef = _firestore.collection('matches').doc('sample_user_1_sample_user_2');
      batch.delete(matchRef);
      
      await batch.commit();
      
      if (kDebugMode) {
        debugPrint('Sample data cleared successfully!');
      }
      
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error clearing sample data: $e');
      }
    }
  }
}
