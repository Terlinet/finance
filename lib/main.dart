import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const TerlineTApp());
}

class TerlineTApp extends StatelessWidget {
  const TerlineTApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TerlineT Controle de Gastos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
