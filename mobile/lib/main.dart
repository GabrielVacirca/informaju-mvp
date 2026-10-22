import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'ui/screens/home_screen.dart';

void main() {
  runApp(const InformAjuApp());
}

class InformAjuApp extends StatelessWidget {
  const InformAjuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'InformAju',
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
