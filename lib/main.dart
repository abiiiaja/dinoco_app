import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'screens/lengkapi_profil_screen.dart';
import 'widgets/bottom_nav_penyedia.dart';
import 'widgets/bottom_nav_penampung.dart';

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
              body: Center(
                child: CircularProgressIndicator(color: Color(0xFF16A34A)),
              ),
            );
          }

          if (snapshot.hasData) {
            // PERUBAHAN: Membungkus logika navigasi ke dalam widget terpisah (AuthWrapper)
            // agar tidak terpanggil berulang kali saat StreamBuilder me-refresh token.
            return AuthWrapper(user: snapshot.data!);
          }

          return const LoginScreen();
        },
      ),
    );
  }
}

// --- WIDGET BARU: AuthWrapper ---
// Menggunakan StatefulWidget agar pengecekan ke database (cekAkunDetail)
// HANYA dieksekusi tepat satu kali (di initState) setiap kali pengguna berhasil masuk.
class AuthWrapper extends StatefulWidget {
  final User user;
  const AuthWrapper({super.key, required this.user});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _isNewUser = true;
  bool _adaError = false;
  String _peranTerakhir = 'Penyedia';

  @override
  void initState() {
    super.initState();
    _periksaDataUser();
  }

  Future<void> _periksaDataUser() async {
    try {
      final detail = await AuthService().cekAkunDetail(widget.user.uid);
      if (mounted) {
        setState(() {
          _isNewUser = detail.isNewUser;
          _peranTerakhir = detail.peranTerakhir;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error memuat AuthWrapper: $e");
      // Jika terjadi gangguan jaringan, kembalikan ke default yang aman (Penyedia)
      // agar pengguna tidak terjebak di halaman loading atau halaman registrasi.
      if (mounted) {
        setState(() {
          _adaError = true;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF16A34A)),
        ),
      );
    }

    // 2. Variabel _adaError DIGUNAKAN DI SINI (ini membuat warning hilang)
    if (_adaError) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.wifi_off_rounded,
                  size: 64,
                  color: Color(0xFFEF4444),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Gagal Memuat Data Pengguna',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A2E1D),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Periksa kembali koneksi internet Anda, lalu coba muat ulang.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _periksaDataUser,
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  label: const Text(
                    'Coba Lagi',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (_isNewUser) {
      return const LengkapiProfilScreen();
    } else {
      // Mengarahkan layar berdasarkan Daya Ingat Peran yang tersimpan
      if (_peranTerakhir == 'Penampung') {
        return const BottomNavPenampung();
      } else {
        return const BottomNavPenyedia();
      }
    }
  }
}
