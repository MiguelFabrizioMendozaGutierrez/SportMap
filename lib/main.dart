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
          surface: const Color(0xFF242C27),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF242C27),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      routerConfig: buildRouter(auth),
    );
  }
}
