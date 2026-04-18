import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const MovieLyfApp());
}

class MovieLyfApp extends StatelessWidget {
  const MovieLyfApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MovieLyf',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F0F0F),
      ),
      home: const SplashScreen(),
    );
  }
}