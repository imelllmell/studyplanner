import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'auth_gate.dart';
import 'firebase_options.dart';
import 'state/auth_state.dart';
import 'state/study_state.dart';
import 'state/theme_state.dart';
import 'messaging/messaging_service.dart';
import 'notifications/fcm_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';

final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
  const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ),
);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  final auth = AuthState();
  final theme = ThemeState();
  final study = StudyState();
  await Future.wait([auth.muat(), theme.muat(), study.muat()]);

  setupMessaging(
    onForegroundMessage: (message) {
      final title = message.notification?.title ?? 'Pesan baru';
      messengerKey.currentState?.showSnackBar(
        SnackBar(content: Text(title)),
      );
    },
  );


  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: theme),
        ChangeNotifierProvider.value(value: study),
      ],
      child: const StudyPlannerApp(),
    ),
  );
}

class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key});

  ThemeData _tema(Brightness mode) {
    final terang = mode == Brightness.light;
    const biru = Color.fromARGB(255, 145, 179, 237);
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: biru, brightness: mode),
      scaffoldBackgroundColor:
          terang ? const Color.fromARGB(255, 238, 245, 255) : null,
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
    final themeMode = context.select<ThemeState, ThemeMode>((s) => s.mode);
    return MaterialApp(
      title: 'StudyPlanner',
      scaffoldMessengerKey: messengerKey,
      theme: _tema(Brightness.light),
      darkTheme: _tema(Brightness.dark),
      themeMode: themeMode,
      home: const AuthGate(),
    );
  }
}