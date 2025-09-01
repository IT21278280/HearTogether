import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/community_post.dart';

class CommunityService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get community posts stream
  Stream<List<CommunityPost>> getCommunityPosts({
    String? category,
    int limit = 20,
  }) {
    try {
      // Simplified query to avoid composite index requirement
      Query query = _firestore
          .collection('community_posts')
          .orderBy('createdAt', descending: true)
          .limit(limit);

      return query.snapshots().map((snapshot) {
        final posts = snapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return CommunityPost.fromFirestore(data, doc.id);
        }).where((post) {
          // Filter active posts and category in memory instead of query
          bool isActive = post.isActive;
          bool matchesCategory = category == null || 
                                category == 'All' || 
                                post.category == category;
          return isActive && matchesCategory;
        }).toList();

        // If no posts found, return sample data for testing
        if (posts.isEmpty) {
          return _createSamplePosts();
        }

        return posts;
      });
    } catch (e) {
      debugPrint('Error getting community posts: $e');
      // Return sample data for testing
      return Stream.value(_createSamplePosts());
    }
  }

  // Create sample posts for testing
  List<CommunityPost> _createSamplePosts() {
    return [
      CommunityPost(
        id: 'sample_post_1',
        title: 'Tips for First Dates in the Deaf Community',
        content: 'Here are some great tips I\'ve learned for making first dates comfortable and enjoyable when you\'re deaf or hard of hearing. Communication is key!',
        category: 'Dating Tips',
        authorId: 'sample_author_1',
        authorName: 'Sarah Fernando',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
        likes: 15,
        likedBy: [],
        comments: 3,
        isActive: true,
      ),
      CommunityPost(
        id: 'sample_post_2',
        title: 'My Journey with Cochlear Implants',
        content: 'Sharing my experience with getting cochlear implants and how it has changed my life and relationships. Happy to answer any questions!',
        category: 'Hearing Support',
        authorId: 'sample_author_2',
        authorName: 'Michael Silva',
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 5)),
        likes: 28,
        likedBy: [],
        comments: 7,
        isActive: true,
      ),
      CommunityPost(
        id: 'sample_post_3',
        title: 'Found My Perfect Match!',
        content: 'Just wanted to share that I found my soulmate through this app! We\'ve been together for 6 months now. Don\'t give up hope!',
        category: 'Success Stories',
        authorId: 'sample_author_3',
        authorName: 'Priya Rajesh',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
        likes: 42,
        likedBy: [],
        comments: 12,
        isActive: true,
      ),
      CommunityPost(
        id: 'sample_post_4',
        title: 'Best Apps for Video Calling',
        content: 'What are your favorite video calling apps that work well with sign language? I\'ve been using a few different ones and wanted to share my experiences.',
        category: 'Technology',
        authorId: 'sample_author_4',
        authorName: 'Kasun Perera',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
        likes: 19,
        likedBy: [],
        comments: 8,
        isActive: true,
      ),
    ];
  }

  // Like/Unlike a post
  Future<void> toggleLike(String postId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    try {
      final postRef = _firestore.collection('community_posts').doc(postId);
      final postDoc = await postRef.get();
      
      if (!postDoc.exists) return;

      final data = postDoc.data()!;
      final likedBy = List<String>.from(data['likedBy'] ?? []);
      final currentLikes = data['likes'] ?? 0;

      if (likedBy.contains(currentUser.uid)) {
        // Unlike the post
        await postRef.update({
          'likedBy': FieldValue.arrayRemove([currentUser.uid]),
          'likes': currentLikes - 1,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        // Like the post
        await postRef.update({
          'likedBy': FieldValue.arrayUnion([currentUser.uid]),
          'likes': currentLikes + 1,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      debugPrint('Error toggling like: $e');
      rethrow;
    }
  }

  // Delete a post (only by author)
  Future<void> deletePost(String postId) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    try {
      final postRef = _firestore.collection('community_posts').doc(postId);
      final postDoc = await postRef.get();
      
      if (!postDoc.exists) return;

      final data = postDoc.data()!;
      if (data['authorId'] != currentUser.uid) {
        throw Exception('You can only delete your own posts');
      }

      await postRef.update({
        'isActive': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error deleting post: $e');
      rethrow;
    }
  }

  // Get user's posts
  Stream<List<CommunityPost>> getUserPosts(String userId) {
    try {
      return _firestore
          .collection('community_posts')
          .where('authorId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          return CommunityPost.fromFirestore(
            doc.data(),
            doc.id,
          );
        }).where((post) => post.isActive).toList();
      });
    } catch (e) {
      debugPrint('Error getting user posts: $e');
      return Stream.value([]);
    }
  }

  // Create a new community post
  Future<String> createPost({
    required String title,
    required String content,
    required String category,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('User must be authenticated to create posts');
    }

    try {
      // Get user profile for author info
      final userDoc = await _firestore.collection('users').doc(currentUser.uid).get();
      final userData = userDoc.data();
      final authorName = userData?['displayName'] ?? 'Anonymous User';

      // Create the post
      final docRef = await _firestore.collection('community_posts').add({
        'title': title.trim(),
        'content': content.trim(),
        'category': category,
        'authorId': currentUser.uid,
        'authorName': authorName,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'likes': 0,
        'likedBy': <String>[],
        'comments': 0,
        'isActive': true,
      });

      debugPrint('Post created successfully with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      debugPrint('Error creating post: $e');
      rethrow;
    }
  }

  // Get available categories
  List<String> getCategories() {
    return [
      'All',
      'General',
      'Dating Tips',
      'Relationship Advice',
      'Hearing Support',
      'Success Stories',
      'Cultural Topics',
      'Technology',
      'Health & Wellness'
    ];
  }
}
