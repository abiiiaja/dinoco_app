import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart'; // Tambahkan ini
import 'package:firebase_auth/firebase_auth.dart'; // Tambahkan ini
import 'screens/login_screen.dart';
//import 'screens/home_screen.dart'; // Tambahkan ini untuk rute otomatis
import 'services/auth_service.dart'; // Tambahkan ini
import 'screens/lengkapi_profil_screen.dart';
import 'widgets/bottom_nav_penyedia.dart'; // Sesuaikan folder jika berbeda

void main() async {
  // 1. Wajib tambahkan dua baris ini untuk inisialisasi Firebase sebelum UI dirender
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // Pastikan firebase_options.dart sudah disetup

  runApp(DevicePreview(enabled: true, builder: (context) => const DinocoApp()));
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
      // 2. Ubah parameter home menjadi StreamBuilder
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Jika aplikasi sedang loading mengecek memori HP
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // Jika ditemukan data sesi/token di HP (User sudah pernah login)
          if (snapshot.hasData) {
            final User user = snapshot.data!;
            // Gunakan FutureBuilder + fungsi cekAkunBaru untuk mengecek ke Firestore
            return FutureBuilder<bool>(
              future: AuthService().cekAkunBaru(user.uid),
              builder: (context, firestoreSnapshot) {
                if (firestoreSnapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }

                final bool isNewUser = firestoreSnapshot.data ?? true;

                if (isNewUser) {
                  return const LengkapiProfilScreen(); // BUKAN LoginScreen()
                } else {
                  return const BottomNavPenyedia();
                }
              },
            );
          }

          // Jika tidak ada sesi (Belum login / Sudah logout)
          return const LoginScreen();
        },
      ),
    );
  }
}
