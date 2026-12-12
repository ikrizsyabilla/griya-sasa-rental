import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart'; // dibuat otomatis oleh: flutterfire configure
import 'providers/cart_provider.dart';
import 'screens/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    // CartProvider dipasang di puncak aplikasi agar bisa diakses semua layar.
    ChangeNotifierProvider(
      create: (_) => CartProvider(),
      child: const GriyaSasaApp(),
    ),
  );
}

class GriyaSasaApp extends StatelessWidget {
  const GriyaSasaApp({super.key});

  @override
  Widget build(BuildContext context) {
    const maroon = Color(0xFF7B2D26);
    return MaterialApp(
      title: 'Griya Sasa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: maroon),
        scaffoldBackgroundColor: const Color(0xFFFDFAEE), // krem, sama dengan blog
        appBarTheme: const AppBarTheme(
          backgroundColor: maroon,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const AuthGate(),
    );
  }
}
