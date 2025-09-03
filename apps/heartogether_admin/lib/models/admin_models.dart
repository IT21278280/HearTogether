import 'package:cloud_firestore/cloud_firestore.dart';

// Import statement to ensure Timestamp is available
export 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;

// Enhanced User Profile for Admin Management
class AdminUserProfile {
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
  final bool isActive;
  final bool isVerified;
  final int reportCount;
  final DateTime? lastLoginAt;
  final int matchCount;
  final int postCount;

  AdminUserProfile({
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
    this.isActive = true,
    this.isVerified = false,
    this.reportCount = 0,
    this.lastLoginAt,
    this.matchCount = 0,
    this.postCount = 0,
  });

  factory AdminUserProfile.fromFirestore(Map<String, dynamic> data, String uid) {
    return AdminUserProfile(
      uid: uid,
      email: data['email']?.toString() ?? '',
      displayName: data['displayName']?.toString() ?? '',
      photoURL: data['photoURL']?.toString() ?? '',
      age: (data['age'] as num?)?.toInt() ?? 0,
      location: data['location']?.toString() ?? '',
      bio: data['bio']?.toString() ?? '',
      occupation: data['occupation']?.toString() ?? '',
      gender: data['gender']?.toString() ?? '',
      hearingStatus: data['hearingStatus']?.toString() ?? '',
      interests: data['interests'] != null ? List<String>.from(data['interests']) : [],
      isActive: data['isActive'] as bool? ?? true,
      isVerified: data['isVerified'] as bool? ?? false,
      isProfileComplete: data['isProfileComplete'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastLoginAt: (data['lastLoginAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      latitude: data['latitude']?.toDouble(),
      longitude: data['longitude']?.toDouble(),
      reportCount: data['reportCount'] ?? 0,
      matchCount: data['matchCount'] ?? 0,
      postCount: data['postCount'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    final data = <String, dynamic>{
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'age': age,
      'location': location,
      'bio': bio,
      'occupation': occupation,
      'interests': interests,
      'gender': gender,
      'hearingStatus': hearingStatus,
      'isProfileComplete': isProfileComplete,
      'isActive': isActive,
      'isVerified': isVerified,
      'reportCount': reportCount,
      'matchCount': matchCount,
      'postCount': postCount,
    };
    
    // Only add non-null values
    if (photoURL.isNotEmpty) data['photoURL'] = photoURL;
    if (latitude != null) data['latitude'] = latitude;
    if (longitude != null) data['longitude'] = longitude;
    
    return data;
  }
}

// Match Model for Admin Management
class AdminMatch {
  final String id;
  final String user1Id;
  final String user2Id;
  final String user1Name;
  final String user2Name;
  final String user1Photo;
  final String user2Photo;
  final DateTime createdAt;
  final String status; // 'pending', 'matched', 'unmatched', 'blocked'
  final bool isReported;
  final String? reportReason;

  AdminMatch({
    required this.id,
    required this.user1Id,
    required this.user2Id,
    required this.user1Name,
    required this.user2Name,
    required this.user1Photo,
    required this.user2Photo,
    required this.createdAt,
    required this.status,
    this.isReported = false,
    this.reportReason,
  });

  factory AdminMatch.fromFirestore(Map<String, dynamic> data, String id) {
    return AdminMatch(
      id: id,
      user1Id: data['user1Id'] ?? '',
      user2Id: data['user2Id'] ?? '',
      user1Name: data['user1Name'] ?? '',
      user2Name: data['user2Name'] ?? '',
      user1Photo: data['user1Photo'] ?? '',
      user2Photo: data['user2Photo'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] ?? 'pending',
      isReported: data['isReported'] ?? false,
      reportReason: data['reportReason'],
    );
  }

  Map<String, dynamic> toFirestore() {
    final data = <String, dynamic>{
      'user1Id': user1Id,
      'user2Id': user2Id,
      'user1Name': user1Name,
      'user2Name': user2Name,
      'user1Photo': user1Photo,
      'user2Photo': user2Photo,
      'createdAt': createdAt,
      'status': status,
      'isReported': isReported,
    };
    
    // Only add non-null values
    if (reportReason != null && reportReason!.isNotEmpty) {
      data['reportReason'] = reportReason;
    }
    
    return data;
  }
}

// Post Model for Admin Management
class AdminPost {
  final String id;
  final String title;
  final String content;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String status; // 'draft', 'published', 'archived'
  final String category;
  final List<String> tags;
  final int likesCount;
  final int commentsCount;
  final bool isReported;
  final String? reportReason;

  AdminPost({
    required this.id,
    required this.title,
    required this.content,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.createdAt,
    this.updatedAt,
    this.status = 'draft',
    this.category = 'General',
    this.tags = const [],
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isReported = false,
    this.reportReason,
  });

  factory AdminPost.fromFirestore(Map<String, dynamic> data, String id) {
    return AdminPost(
      id: id,
      title: data['title']?.toString() ?? '',
      content: data['content']?.toString() ?? '',
      authorId: data['authorId']?.toString() ?? '',
      authorName: data['authorName']?.toString() ?? '',
      authorAvatar: data['authorAvatar']?.toString(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      status: data['status']?.toString() ?? 'draft',
      category: data['category']?.toString() ?? 'General',
      tags: data['tags'] != null ? List<String>.from(data['tags']) : <String>[],
      likesCount: (data['likesCount'] as num?)?.toInt() ?? 0,
      commentsCount: (data['commentsCount'] as num?)?.toInt() ?? 0,
      isReported: data['isReported'] as bool? ?? false,
      reportReason: data['reportReason']?.toString(),
    );
  }

  Map<String, dynamic> toFirestore() {
    final data = <String, dynamic>{
      'title': title,
      'content': content,
      'authorId': authorId,
      'authorName': authorName,
      'createdAt': createdAt,
      'status': status,
      'category': category,
      'tags': tags,
      'likesCount': likesCount,
      'commentsCount': commentsCount,
      'isReported': isReported,
    };
    
    // Only add non-null values
    if (authorAvatar != null) data['authorAvatar'] = authorAvatar;
    if (updatedAt != null) data['updatedAt'] = updatedAt;
    if (reportReason != null) data['reportReason'] = reportReason;
    
    return data;
  }
}

// Report Model for Admin Management
class AdminReport {
  final String id;
  final String reporterId;
  final String reporterName;
  final String reportedUserId;
  final String reportedUserName;
  final String reason;
  final String description;
  final String type; // 'user', 'post', 'match'
  final String? contentId;
  final DateTime createdAt;
  final String status; // 'pending', 'reviewed', 'resolved', 'dismissed'
  final String? adminNotes;
  final String? actionTaken;

  AdminReport({
    required this.id,
    required this.reporterId,
    required this.reporterName,
    required this.reportedUserId,
    required this.reportedUserName,
    required this.reason,
    required this.description,
    required this.type,
    this.contentId,
    required this.createdAt,
    this.status = 'pending',
    this.adminNotes,
    this.actionTaken,
  });

  factory AdminReport.fromFirestore(Map<String, dynamic> data, String id) {
    return AdminReport(
      id: id,
      reporterId: data['reporterId'] ?? '',
      reporterName: data['reporterName'] ?? '',
      reportedUserId: data['reportedUserId'] ?? '',
      reportedUserName: data['reportedUserName'] ?? '',
      reason: data['reason'] ?? '',
      description: data['description'] ?? '',
      type: data['type'] ?? 'user',
      contentId: data['contentId'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] ?? 'pending',
      adminNotes: data['adminNotes'],
      actionTaken: data['actionTaken'],
    );
  }

  Map<String, dynamic> toFirestore() {
    final data = <String, dynamic>{
      'reporterId': reporterId,
      'reporterName': reporterName,
      'reportedUserId': reportedUserId,
      'reportedUserName': reportedUserName,
      'reason': reason,
      'description': description,
      'type': type,
      'createdAt': createdAt,
      'status': status,
    };
    
    // Only add non-null values
    if (contentId != null && contentId!.isNotEmpty) {
      data['contentId'] = contentId;
    }
    if (adminNotes != null && adminNotes!.isNotEmpty) {
      data['adminNotes'] = adminNotes;
    }
    if (actionTaken != null && actionTaken!.isNotEmpty) {
      data['actionTaken'] = actionTaken;
    }
    
    return data;
  }
}

// Analytics Model
class AdminAnalytics {
  final int totalUsers;
  final int activeUsers;
  final int newUsersToday;
  final int totalMatches;
  final int totalPosts;
  final int pendingReports;
  final int verifiedUsers;
  final Map<String, int> usersByGender;
  final Map<String, int> usersByHearingStatus;
  final Map<String, int> usersByLocation;

  AdminAnalytics({
    required this.totalUsers,
    required this.activeUsers,
    required this.newUsersToday,
    required this.totalMatches,
    required this.totalPosts,
    required this.pendingReports,
    required this.verifiedUsers,
    required this.usersByGender,
    required this.usersByHearingStatus,
    required this.usersByLocation,
  });
}
