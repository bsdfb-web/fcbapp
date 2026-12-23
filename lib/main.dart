import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';

void main() async {
  // ضروري جداً حتى يضمن تهيئة فلاتر قبل الاتصال بـ Firebase
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const BarcaApp());
}

class BarcaApp extends StatelessWidget {
  const BarcaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FC Barcelona App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF004D98), // أزرق برشلونة
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF004D98),
          primary: const Color(0xFF004D98),
          secondary: const Color(0xFFA50044), // قرمزي برشلونة
          tertiary: const Color(0xFFEDBB00), // ذهبي برشلونة
        ),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}