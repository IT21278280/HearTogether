import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  runApp(const ProviderScope(child: AdminApp()));
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'HearTogether Admin',
    routerConfig: buildRouter(),
    theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xFF0A2647)),
    debugShowCheckedModeBanner: false,
  );
}
