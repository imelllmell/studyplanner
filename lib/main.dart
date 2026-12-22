import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_gate.dart';
import 'firebase_options.dart';
import 'notifications/fcm_service.dart';
import 'state/auth_state.dart';
import 'state/study_state.dart';
import 'state/theme_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthState()..muat()),
        ChangeNotifierProvider(create: (_) => ThemeState()..muat()),
        ChangeNotifierProvider(create: (_) => StudyState()..muat()),
      ],
      child: const StudyPlannerApp(),
    ),
  );

  // Menjalankan inisialisasi FCM tanpa menahan pembukaan aplikasi.
  unawaited(FcmService.init());
}

class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key});

  ThemeData _tema(Brightness mode) {
    final terang = mode == Brightness.light;
    const biru = Color.fromARGB(255, 145, 179, 237);

    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: biru, brightness: mode),
      scaffoldBackgroundColor: terang
          ? const Color.fromARGB(255, 238, 245, 255)
          : null,
      appBarTheme: const AppBarTheme(
        backgroundColor: biru,
        foregroundColor: Colors.white,
      ),
      cardTheme: CardThemeData(
        color: terang ? Colors.white : null,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      inputDecorationTheme: const InputDecorationTheme(filled: true),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: biru,
        foregroundColor: Colors.white,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyPlanner',
      theme: _tema(Brightness.light),
      darkTheme: _tema(Brightness.dark),
      themeMode: context.watch<ThemeState>().gelap
          ? ThemeMode.dark
          : ThemeMode.light,
      home: const AuthGate(),
    );
  }
}
