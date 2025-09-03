import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:developer' as developer;
import 'dart:math';

class SampleDataService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final Random _random = Random();

  static const List<String> _firstNames = [
    'Alex', 'Jordan', 'Taylor', 'Casey', 'Morgan', 'Riley', 'Avery', 'Quinn',
    'Sam', 'Blake', 'Cameron', 'Drew', 'Emery', 'Finley', 'Harper', 'Hayden',
    'Jamie', 'Kendall', 'Logan', 'Marley', 'Parker', 'Peyton', 'Reese', 'Sage'
  ];

  static const List<String> _lastNames = [
    'Smith', 'Johnson', 'Williams', 'Brown', 'Jones', 'Garcia', 'Miller', 'Davis',
    'Rodriguez', 'Martinez', 'Hernandez', 'Lopez', 'Gonzalez', 'Wilson', 'Anderson',
    'Thomas', 'Taylor', 'Moore', 'Jackson', 'Martin', 'Lee', 'Perez', 'Thompson', 'White'
  ];

  static const List<String> _locations = [
    'New York, NY', 'Los Angeles, CA', 'Chicago, IL', 'Houston, TX', 'Phoenix, AZ',
    'Philadelphia, PA', 'San Antonio, TX', 'San Diego, CA', 'Dallas, TX', 'San Jose, CA',
    'Austin, TX', 'Jacksonville, FL', 'Fort Worth, TX', 'Columbus, OH', 'Charlotte, NC'
  ];

  static const List<String> _hearingStatuses = [
    'Deaf', 'Hard of Hearing', 'Hearing', 'Cochlear Implant User'
  ];

  static const List<String> _genders = [
    'Male', 'Female', 'Non-binary', 'Prefer not to say'
  ];

  static const List<String> _interests = [
    'Music', 'Art', 'Sports', 'Reading', 'Cooking', 'Travel', 'Photography',
    'Gaming', 'Fitness', 'Movies', 'Dancing', 'Technology', 'Nature', 'Fashion'
  ];

  static const List<String> _occupations = [
    'Software Engineer', 'Teacher', 'Designer', 'Doctor', 'Artist', 'Writer',
    'Chef', 'Photographer', 'Student', 'Nurse', 'Therapist', 'Consultant'
  ];

  static const List<String> _postTitles = [
    'New to the deaf community - looking for friends!',
    'ASL practice group meetup this weekend',
    'Recommendations for hearing aid maintenance?',
    'Inclusive workplace experiences',
    'Favorite deaf-friendly restaurants in town',
    'Sign language learning resources',
    'Cochlear implant journey - AMA',
    'Dating tips for the deaf community',
    'Accessibility improvements we need',
    'Celebrating deaf culture and pride'
  ];

  static const List<String> _postContents = [
    'Just moved to the city and would love to connect with others in the deaf community. Any suggestions for local groups or events?',
    'Starting a weekly ASL practice group at the community center. All skill levels welcome! Message me for details.',
    'My hearing aids have been acting up lately. Does anyone have recommendations for good maintenance practices?',
    'Sharing my experience working in tech as a deaf professional. Happy to answer questions about workplace accommodations.',
    'Looking for restaurant recommendations that are deaf-friendly with good lighting and understanding staff.',
    'Compiled a list of great resources for learning sign language. Would love to hear about your favorites too!',
    'Had my cochlear implant for 2 years now. Ask me anything about the process, recovery, or daily life with CI.',
    'Dating can be challenging when you\'re deaf. What are some tips that have worked for you?',
    'What accessibility improvements would you most like to see in public spaces and businesses?',
    'Celebrating the rich culture and community we have. What aspects of deaf culture mean the most to you?'
  ];

  // Generate sample users
  static Future<bool> generateSampleUsers({int count = 20}) async {
    try {
      final batch = _firestore.batch();
      
      for (int i = 0; i < count; i++) {
        final firstName = _firstNames[_random.nextInt(_firstNames.length)];
        final lastName = _lastNames[_random.nextInt(_lastNames.length)];
        final email = '${firstName.toLowerCase()}.${lastName.toLowerCase()}@example.com';
        
        final docRef = _firestore.collection('users').doc();
        final userData = {
          'uid': docRef.id,
          'displayName': '$firstName $lastName',
          'email': email,
          'age': 18 + _random.nextInt(50),
          'location': _locations[_random.nextInt(_locations.length)],
          'gender': _genders[_random.nextInt(_genders.length)],
          'hearingStatus': _hearingStatuses[_random.nextInt(_hearingStatuses.length)],
          'interests': _getRandomInterests(),
          'occupation': _occupations[_random.nextInt(_occupations.length)],
          'bio': 'Hello! I\'m $firstName and I\'m excited to connect with others in the deaf community.',
          'isProfileComplete': true,
          'createdAt': FieldValue.serverTimestamp(),
          'lastLoginAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'isActive': true,
          'isVerified': _random.nextBool(),
          'isBanned': false,
          'matchCount': _random.nextInt(10),
          'postCount': _random.nextInt(5),
          'reportCount': 0,
          'photoURL': '',
        };

        batch.set(docRef, userData);
      }
      
      await batch.commit();
      developer.log('Generated $count sample users', name: 'SampleDataService');
      return true;
    } catch (e) {
      developer.log('Error generating sample users: $e', name: 'SampleDataService');
      return false;
    }
  }

  // Generate sample posts
  static Future<bool> generateSamplePosts({int count = 15}) async {
    try {
      // Get some user IDs first
      final usersSnapshot = await _firestore.collection('users').limit(10).get();
      if (usersSnapshot.docs.isEmpty) {
        developer.log('No users found for generating posts', name: 'SampleDataService');
        return false;
      }

      final batch = _firestore.batch();
      
      for (int i = 0; i < count; i++) {
        final randomUser = usersSnapshot.docs[_random.nextInt(usersSnapshot.docs.length)];
        final userData = randomUser.data();
        
        final docRef = _firestore.collection('community_posts').doc();
        final postData = {
          'id': docRef.id,
          'title': _postTitles[_random.nextInt(_postTitles.length)],
          'content': _postContents[_random.nextInt(_postContents.length)],
          'authorId': randomUser.id,
          'authorName': userData['displayName']?.toString().trim().isNotEmpty == true 
              ? userData['displayName'].toString().trim() 
              : 'Anonymous',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'likesCount': _random.nextInt(20),
          'commentsCount': _random.nextInt(10),
          'isReported': _random.nextInt(10) == 0,
          'isActive': true,
          'tags': _getRandomInterests().take(2).toList(),
        };

        batch.set(docRef, postData);
      }
      
      await batch.commit();
      developer.log('Generated $count sample posts', name: 'SampleDataService');
      return true;
    } catch (e) {
      developer.log('Error generating sample posts: $e', name: 'SampleDataService');
      return false;
    }
  }

  // Generate sample matches
  static Future<bool> generateSampleMatches({int count = 10}) async {
    try {
      final usersSnapshot = await _firestore.collection('users').limit(20).get();
      if (usersSnapshot.docs.length < 2) {
        developer.log('Not enough users for generating matches', name: 'SampleDataService');
        return false;
      }

      final batch = _firestore.batch();
      
      for (int i = 0; i < count; i++) {
        final user1 = usersSnapshot.docs[_random.nextInt(usersSnapshot.docs.length)];
        var user2 = usersSnapshot.docs[_random.nextInt(usersSnapshot.docs.length)];
        
        // Ensure different users
        while (user2.id == user1.id) {
          user2 = usersSnapshot.docs[_random.nextInt(usersSnapshot.docs.length)];
        }
        
        final docRef = _firestore.collection('matches').doc();
        
        // Get user data safely
        final user1Data = user1.data();
        final user2Data = user2.data();
        
        final user1Name = user1Data['displayName']?.toString().trim().isNotEmpty == true 
            ? user1Data['displayName'].toString().trim() 
            : 'User 1';
        final user2Name = user2Data['displayName']?.toString().trim().isNotEmpty == true 
            ? user2Data['displayName'].toString().trim() 
            : 'User 2';
        
        final user1Photo = user1Data['photoURL']?.toString().trim() ?? '';
        final user2Photo = user2Data['photoURL']?.toString().trim() ?? '';
        
        final matchStatuses = ['pending', 'matched', 'unmatched', 'blocked'];
        final isReported = _random.nextInt(10) == 0; // 10% chance of being reported
        
        final matchData = <String, dynamic>{
          'user1Id': user1.id,
          'user2Id': user2.id,
          'user1Name': user1Name,
          'user2Name': user2Name,
          'user1Photo': user1Photo,
          'user2Photo': user2Photo,
          'createdAt': FieldValue.serverTimestamp(),
          'status': matchStatuses[_random.nextInt(matchStatuses.length)],
          'isReported': isReported,
        };
        
        // Add report reason only if reported
        if (isReported) {
          final reportReasons = [
            'Inappropriate behavior',
            'Fake profile',
            'Harassment',
            'Spam',
            'Other'
          ];
          matchData['reportReason'] = reportReasons[_random.nextInt(reportReasons.length)];
        }
        
        // Remove any null values before sending to Firebase
        matchData.removeWhere((key, value) => value == null);

        batch.set(docRef, matchData);
      }
      
      await batch.commit();
      developer.log('Generated $count sample matches', name: 'SampleDataService');
      return true;
    } catch (e) {
      developer.log('Error generating sample matches: $e', name: 'SampleDataService');
      return false;
    }
  }

  // Generate sample reports
  static Future<bool> generateSampleReports({int count = 5}) async {
    try {
      final usersSnapshot = await _firestore.collection('users').limit(10).get();
      final postsSnapshot = await _firestore.collection('community_posts').limit(5).get();
      
      if (usersSnapshot.docs.isEmpty) {
        developer.log('No users found for generating reports', name: 'SampleDataService');
        return false;
      }

      final batch = _firestore.batch();
      final reportReasons = ['Spam', 'Harassment', 'Inappropriate Content', 'Fake Profile', 'Other'];
      final statuses = ['pending', 'reviewed', 'resolved'];
      
      for (int i = 0; i < count; i++) {
        final reporter = usersSnapshot.docs[_random.nextInt(usersSnapshot.docs.length)];
        final reported = usersSnapshot.docs[_random.nextInt(usersSnapshot.docs.length)];
        
        final docRef = _firestore.collection('reports').doc();
        final reportData = {
          'id': docRef.id,
          'reporterId': reporter.id,
          'reporterName': reporter.data()['displayName']?.toString().trim().isNotEmpty == true 
              ? reporter.data()['displayName'].toString().trim() 
              : 'Anonymous',
          'reportedUserId': reported.id,
          'reportedUserName': reported.data()['displayName']?.toString().trim().isNotEmpty == true 
              ? reported.data()['displayName'].toString().trim() 
              : 'Anonymous',
          'reason': reportReasons[_random.nextInt(reportReasons.length)],
          'description': 'This user has been engaging in inappropriate behavior.',
          'status': statuses[_random.nextInt(statuses.length)],
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        };

        // Sometimes add post reference
        if (postsSnapshot.docs.isNotEmpty && _random.nextBool()) {
          final post = postsSnapshot.docs[_random.nextInt(postsSnapshot.docs.length)];
          reportData['reportedPostId'] = post.id;
          reportData['reportedPostTitle'] = post.data()['title']?.toString().trim().isNotEmpty == true 
              ? post.data()['title'].toString().trim() 
              : 'Post';
        }

        batch.set(docRef, reportData);
      }
      
      await batch.commit();
      developer.log('Generated $count sample reports', name: 'SampleDataService');
      return true;
    } catch (e) {
      developer.log('Error generating sample reports: $e', name: 'SampleDataService');
      return false;
    }
  }

  // Generate all sample data
  static Future<bool> generateAllSampleData() async {
    try {
      developer.log('Starting sample data generation...', name: 'SampleDataService');
      
      await generateSampleUsers(count: 25);
      await Future.delayed(const Duration(seconds: 2));
      
      await generateSamplePosts(count: 20);
      await Future.delayed(const Duration(seconds: 2));
      
      await generateSampleMatches(count: 15);
      await Future.delayed(const Duration(seconds: 2));
      
      await generateSampleReports(count: 8);
      
      developer.log('Sample data generation completed!', name: 'SampleDataService');
      return true;
    } catch (e) {
      developer.log('Error generating all sample data: $e', name: 'SampleDataService');
      return false;
    }
  }

  // Helper method to get random interests
  static List<String> _getRandomInterests() {
    final shuffled = List<String>.from(_interests)..shuffle(_random);
    return shuffled.take(2 + _random.nextInt(4)).toList(); // 2-5 interests
  }

  // Clear all data (for testing)
  static Future<bool> clearAllData() async {
    try {
      final collections = ['users', 'community_posts', 'matches', 'reports'];
      
      for (final collection in collections) {
        final snapshot = await _firestore.collection(collection).get();
        final batch = _firestore.batch();
        
        for (final doc in snapshot.docs) {
          batch.delete(doc.reference);
        }
        
        await batch.commit();
      }
      
      developer.log('All sample data cleared', name: 'SampleDataService');
      return true;
    } catch (e) {
      developer.log('Error clearing data: $e', name: 'SampleDataService');
      return false;
    }
  }
}
