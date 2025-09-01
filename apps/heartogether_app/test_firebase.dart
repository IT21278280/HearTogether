import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'lib/firebase_options.dart';

void main() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('✅ Firebase configuration is valid and initialized successfully');
    debugPrint('Project ID: ${Firebase.app().options.projectId}');
    debugPrint('API Key: ${Firebase.app().options.apiKey}');
    debugPrint('Messaging Sender ID: ${Firebase.app().options.messagingSenderId}');
  } catch (e) {
    debugPrint('❌ Firebase initialization failed: $e');
  }
}
