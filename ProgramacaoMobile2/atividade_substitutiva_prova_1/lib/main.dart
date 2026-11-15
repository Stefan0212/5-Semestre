import 'package:flutter/material.dart';
import 'core/constants/app_color.dart';
import 'ui/screens/main_screen.dart';

void main() {
  runApp(const AbasteceApp());
}

class AbasteceApp extends StatelessWidget {
  const AbasteceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Abastece+',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.bg,
        primaryColor: AppColors.head,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.head),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.head,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      // A home agora aponta para a MainScreen
      home: const MainScreen(),
    );
  }
}