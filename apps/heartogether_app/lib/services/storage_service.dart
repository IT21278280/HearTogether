import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'logger_service.dart';

class StorageService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  
  /// Upload profile photo to Firebase Storage
  static Future<String?> uploadProfilePhoto(File imageFile) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        LoggerService.error('No authenticated user for photo upload', null, 'Storage');
        return null;
      }
      
      LoggerService.info('Starting profile photo upload for user: ${user.uid}', 'Storage');
      
      // Create unique filename
      final fileName = 'profile_${user.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child('profile_photos').child(fileName);
      
      // Upload file with metadata
      final metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {
          'userId': user.uid,
          'uploadedAt': DateTime.now().toIso8601String(),
        },
      );
      
      LoggerService.info('Uploading file: $fileName', 'Storage');
      final uploadTask = ref.putFile(imageFile, metadata);
      
      // Monitor upload progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
        LoggerService.info('Upload progress: ${progress.toStringAsFixed(1)}%', 'Storage');
      });
      
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      LoggerService.success('Profile photo uploaded successfully: $downloadUrl', 'Storage');
      return downloadUrl;
      
    } catch (e) {
      LoggerService.error('Failed to upload profile photo', e, 'Storage');
      return null;
    }
  }
  
  /// Delete old profile photo
  static Future<bool> deleteProfilePhoto(String photoUrl) async {
    try {
      if (photoUrl.isEmpty) return true;
      
      LoggerService.info('Deleting old profile photo: $photoUrl', 'Storage');
      final ref = _storage.refFromURL(photoUrl);
      await ref.delete();
      
      LoggerService.success('Old profile photo deleted successfully', 'Storage');
      return true;
    } catch (e) {
      LoggerService.warning('Failed to delete old profile photo', 'Storage');
      // Don't fail the operation if old photo can't be deleted
      return true;
    }
  }
  
  /// Get storage usage for user
  static Future<int> getUserStorageUsage() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return 0;
      
      final ref = _storage.ref().child('profile_photos');
      final result = await ref.listAll();
      
      int totalSize = 0;
      for (final item in result.items) {
        if (item.name.contains(user.uid)) {
          final metadata = await item.getMetadata();
          totalSize += metadata.size ?? 0;
        }
      }
      
      LoggerService.info('User storage usage: ${(totalSize / 1024 / 1024).toStringAsFixed(2)} MB', 'Storage');
      return totalSize;
    } catch (e) {
      LoggerService.error('Failed to get storage usage', e, 'Storage');
      return 0;
    }
  }
}
