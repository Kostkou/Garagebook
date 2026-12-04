import 'package:flutter/material.dart';

import 'screens/main_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const GarageBookApp());
}

class GarageBookApp extends StatelessWidget {
  const GarageBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GarageBook',
      theme: AppTheme.darkTheme,
      home: const MainScreen(),
    );
  }
}
