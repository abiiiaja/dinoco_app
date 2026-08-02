import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'screens/lengkapi_profil_screen.dart';
import 'widgets/bottom_nav_penyedia.dart';
import 'widgets/bottom_nav_penampung.dart'; // Tambahan Import

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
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
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasData) {
            final User user = snapshot.data!;
            // PERUBAHAN: Memanggil cekAkunDetail untuk mendapatkan peran
            return FutureBuilder<({bool isNewUser, String peranTerakhir})>(
              future: AuthService().cekAkunDetail(user.uid),
              builder: (context, firestoreSnapshot) {
                if (firestoreSnapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }

                final isNewUser = firestoreSnapshot.data?.isNewUser ?? true;
                final peranTerakhir =
                    firestoreSnapshot.data?.peranTerakhir ?? 'Penyedia';

                if (isNewUser) {
                  return const LengkapiProfilScreen();
                } else {
                  // PERUBAHAN: Arahkan layar berdasarkan Daya Ingat Peran
                  if (peranTerakhir == 'Penampung') {
                    return const BottomNavPenampung();
                  } else {
                    return const BottomNavPenyedia();
                  }
                }
              },
            );
          }

          return const LoginScreen();
        },
      ),
    );
  }
}
