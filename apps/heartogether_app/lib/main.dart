import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'l10n/strings.dart';
import 'router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Performance optimizations
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
  ));
  
  // Initialize Firebase with timeout for faster startup
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).timeout(const Duration(seconds: 10));
    if (kDebugMode) {
      debugPrint('Firebase initialized successfully');
    }
  } catch (e) {
    if (kDebugMode) {
      debugPrint('Firebase initialization error: $e');
    }
    // Continue without Firebase - app will handle this gracefully
  }
  
  runApp(const ProviderScope(child: HearTogetherApp()));
}

class LangNotifier extends StateNotifier<String> {
  LangNotifier() : super(L.en);
  void setLang(String c) => state = c;
}
final langProvider = StateNotifierProvider<LangNotifier, String>((ref) => LangNotifier());

class HearTogetherApp extends ConsumerWidget {
  const HearTogetherApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(langProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'HearTogether',
      theme: AppTheme.light(),
      routerConfig: buildRouter(ref),
      locale: Locale(lang),
      supportedLocales: const [Locale('en'), Locale('si'), Locale('ta')],
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.noScaling, // Prevent text scaling issues
          ),
          child: child!,
        );
      },
    );
  }
}
