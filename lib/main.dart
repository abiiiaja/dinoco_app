import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart'; 
import 'screens/login_screen.dart'; // Pastikan file ini sudah ada di folder lib/screens/

void main() {
  runApp(
    DevicePreview(
      enabled: true, 
      builder: (context) => const DinocoApp(),
    ),
  );
}

class DinocoApp extends StatelessWidget {
  const DinocoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      title: 'DINOCO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF16A34A),
        scaffoldBackgroundColor: const Color(0xFFF0FDF4),
        fontFamily: 'Inter',
      ),
      home: const LoginScreen(),
    );
  }
}