import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'routes/app_router.dart';
import 'viewmodels/auth_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? setupError;
  try {
    await Firebase.initializeApp();
  } catch (e) {
    setupError = e.toString();
  }
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthViewModel(setupError),
      child: const SportMapApp(),
    ),
  );
}

class SportMapApp extends StatelessWidget {
  const SportMapApp({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return MaterialApp.router(
      title: 'SportMap',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121714),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB9F567),
          brightness: Brightness.dark,
          surface: const Color(0xFF202A23),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF121714),
          foregroundColor: Color(0xFFF5F7F5),
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF202A23),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFB9F567),
            foregroundColor: const Color(0xFF121714),
            textStyle: const TextStyle(fontWeight: FontWeight.w800),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Color(0xFF202A23),
          indicatorColor: Color(0xFFB9F567),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF202A23),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 17,
          ),
        ),
      ),
      routerConfig: buildRouter(auth),
    );
  }
}
