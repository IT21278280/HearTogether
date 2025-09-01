import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';

class UserService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Stream<UserProfile?> getUserProfile(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? UserProfile.fromFirestore(doc.data()!, doc.id) : null);
  }

  Stream<UserProfile?> getCurrentUserProfile() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(null);
    return getUserProfile(user.uid);
  }

  Future<UserProfile?> getUserProfileOnce(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    return doc.exists ? UserProfile.fromFirestore(doc.data()!, doc.id) : null;
  }

  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(uid).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> completeProfile({
    required String displayName,
    required String bio,
    required int age,
    required String location,
    required String hearingStatus,
    required List<String> interests,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('No authenticated user');

    await updateUserProfile(user.uid, {
      'displayName': displayName,
      'bio': bio,
      'age': age,
      'location': location,
      'hearingStatus': hearingStatus,
      'interests': interests,
      'isProfileComplete': true,
    });
  }
}
