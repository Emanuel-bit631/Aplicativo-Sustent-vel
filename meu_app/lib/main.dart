import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const EcoEnergiaApp());
}

class EcoEnergiaApp extends StatelessWidget {
  const EcoEnergiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoEnergia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      // Define a tela de login como a primeira tela ao abrir o aplicativo
      home: const LoginScreen(),
    );
  }
}