import 'package:flutter/material.dart';
import 'screens/config_screen.dart';

void main() {
  runApp(const AgroAhpApp());
}

class AgroAhpApp extends StatelessWidget {
  const AgroAhpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Agro-AHP Pro',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const ConfigScreen(),
    );
  }
}
