import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'utils/constants.dart';

/// Ứng dụng QuickEats Demo - So sánh trải nghiệm với và không có Google Maps
void main() {
  runApp(const QuickEatsApp());
}

class QuickEatsApp extends StatelessWidget {
  const QuickEatsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}
