import 'package:flutter/foundation.dart';

class LoggerService {
  static const String _tag = 'HearTogether';
  
  static void debug(String message, [String? tag]) {
    if (kDebugMode) {
      print('🐛 [$_tag${tag != null ? ':$tag' : ''}] $message');
    }
  }
  
  static void info(String message, [String? tag]) {
    if (kDebugMode) {
      print('ℹ️ [$_tag${tag != null ? ':$tag' : ''}] $message');
    }
  }
  
  static void warning(String message, [String? tag]) {
    if (kDebugMode) {
      print('⚠️ [$_tag${tag != null ? ':$tag' : ''}] $message');
    }
  }
  
  static void error(String message, [Object? error, String? tag]) {
    if (kDebugMode) {
      print('❌ [$_tag${tag != null ? ':$tag' : ''}] $message');
      if (error != null) {
        print('   Error details: $error');
      }
    }
  }
  
  static void success(String message, [String? tag]) {
    if (kDebugMode) {
      print('✅ [$_tag${tag != null ? ':$tag' : ''}] $message');
    }
  }
  
  static void network(String message, [String? tag]) {
    if (kDebugMode) {
      print('🌐 [$_tag${tag != null ? ':$tag' : ''}] $message');
    }
  }
  
  static void auth(String message, [String? tag]) {
    if (kDebugMode) {
      print('🔐 [$_tag${tag != null ? ':$tag' : ''}] $message');
    }
  }
  
  static void database(String message, [String? tag]) {
    if (kDebugMode) {
      print('🗄️ [$_tag${tag != null ? ':$tag' : ''}] $message');
    }
  }
}
