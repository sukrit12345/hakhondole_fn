// lib/main.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';

// ---!! 1. Import หน้าจอหลักๆ ที่จะใช้ใน Routes !!---
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
// ไม่จำเป็นต้อง import หน้าใน Flow ลืมรหัสผ่านที่นี่แล้ว

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('th_TH', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const Color primaryPink = Colors.pink;

    return MaterialApp(
      title: 'หาคนดูแล',
      theme: ThemeData(
        // ... (ส่วนของ Theme ทั้งหมดของคุณเหมือนเดิมทุกประการ) ...
        primarySwatch: Colors.pink,
        primaryColor: primaryPink,
        colorScheme: Theme.of(context).colorScheme.copyWith(
          primary: primaryPink,
          secondary: primaryPink,
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: primaryPink,
          selectionColor: primaryPink,
          selectionHandleColor: primaryPink,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(
            backgroundColor: MaterialStateProperty.all(primaryPink),
            foregroundColor: MaterialStateProperty.all(Colors.white),
            shape: MaterialStateProperty.all(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            padding: MaterialStateProperty.all(
              const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            ),
          )
        ),
        textButtonTheme: TextButtonThemeData(
          style: ButtonStyle(
            foregroundColor: MaterialStateProperty.all(primaryPink),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          labelStyle: TextStyle(color: Colors.grey.shade600),
          floatingLabelStyle: TextStyle(color: Colors.grey.shade600),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primaryPink, width: 2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F8F8),
        textTheme: GoogleFonts.promptTextTheme(Theme.of(context).textTheme),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: ButtonStyle(
             side: MaterialStateProperty.all(BorderSide(color: Colors.grey.shade300)),
             foregroundColor: MaterialStateProperty.all(Colors.grey.shade700),
             shape: MaterialStateProperty.all(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            padding: MaterialStateProperty.all(
              const EdgeInsets.symmetric(vertical: 14),
            ),
          )
        )
      ),
      debugShowCheckedModeBanner: false,

      // ---!! 2. กำหนด Routes พื้นฐานของแอป !!---
      // การใช้ onGenerateRoute ไม่จำเป็นอีกต่อไปสำหรับ Flow ปัจจุบัน
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
      },

      // ---!! 3. ลบ onGenerateRoute ที่ไม่จำเป็นออก !!-----
      // onGenerateRoute: (settings) {
      //   // ... โค้ดส่วนนี้ไม่จำเป็นแล้ว เพราะเราไม่ได้ใช้ Deep Link ...
      // },

    );
  }
}

// ---!! โค้ดสมมติเพื่อทำให้ไฟล์นี้ทำงานได้ (ให้ลบออกเมื่อใช้จริง) !!---
class LoginScreen extends StatelessWidget {
  const LoginScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Login')),
    body: Center(child: TextButton(onPressed: () => Navigator.pushNamed(context, '/'), child: const Text('ไปหน้าล็อกอิน'))),
  );
}

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Register')),
    body: const Center(child: Text('Register Screen')),
  );
}

// โค้ดจำลอง HomeScreen ที่จำเป็นสำหรับ routes
class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Home')),
    body: const Center(child: Text('Home Screen')),
  );
}
// -----------------------------------------------------------------------