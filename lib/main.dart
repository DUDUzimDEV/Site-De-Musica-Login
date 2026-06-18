import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const SiteMusicaApp());
}

class SiteMusicaApp extends StatelessWidget {
  const SiteMusicaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Site Musica',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF101216),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1DB954),
          brightness: Brightness.dark,
          primary: const Color(0xFF1DB954),
          secondary: const Color(0xFF8A2BE2),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF121418),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const LoginScreen(),
    );
  }
}
