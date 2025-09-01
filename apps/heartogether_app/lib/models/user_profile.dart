class UserProfile {
  final String uid;
  final String email;
  final String displayName;
  final String photoURL;
  final int age;
  final String location;
  final String bio;
  final String occupation;
  final List<String> interests;
  final String gender;
  final String hearingStatus;
  final bool isProfileComplete;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final double? latitude;
  final double? longitude;

  UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.photoURL,
    required this.age,
    required this.location,
    required this.bio,
    required this.occupation,
    required this.interests,
    required this.gender,
    required this.hearingStatus,
    required this.isProfileComplete,
    this.createdAt,
    this.updatedAt,
    this.latitude,
    this.longitude,
  });

  factory UserProfile.fromFirestore(Map<String, dynamic> data, String uid) {
    return UserProfile(
      uid: uid,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      photoURL: data['photoURL'] ?? '',
      age: data['age'] ?? 0,
      location: data['location'] ?? '',
      bio: data['bio'] ?? '',
      occupation: data['occupation'] ?? '',
      interests: List<String>.from(data['interests'] ?? []),
      gender: data['gender'] ?? '',
      hearingStatus: data['hearingStatus'] ?? '',
      isProfileComplete: data['isProfileComplete'] ?? false,
      createdAt: data['createdAt']?.toDate(),
      updatedAt: data['updatedAt']?.toDate(),
      latitude: data['latitude']?.toDouble(),
      longitude: data['longitude']?.toDouble(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoURL': photoURL,
      'age': age,
      'location': location,
      'bio': bio,
      'occupation': occupation,
      'interests': interests,
      'gender': gender,
      'hearingStatus': hearingStatus,
      'isProfileComplete': isProfileComplete,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  UserProfile copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoURL,
    int? age,
    String? location,
    String? bio,
    String? occupation,
    List<String>? interests,
    String? gender,
    String? hearingStatus,
    bool? isProfileComplete,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? latitude,
    double? longitude,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoURL: photoURL ?? this.photoURL,
      age: age ?? this.age,
      location: location ?? this.location,
      bio: bio ?? this.bio,
      occupation: occupation ?? this.occupation,
      interests: interests ?? this.interests,
      gender: gender ?? this.gender,
      hearingStatus: hearingStatus ?? this.hearingStatus,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
