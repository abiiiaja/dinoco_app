import 'package:flutter/material.dart';
import '../widgets/custom_button.dart';
import '../services/auth_service.dart'; // 1. Tambahkan import ini

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // Ikon Logo DINOCO (Daun)
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7), // Hijau muda
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.eco, // Ikon daun bawaan Flutter
                  size: 40,
                  color: Color(0xFF16A34A), // Hijau tua
                ),
              ),
              const SizedBox(height: 24),

              // Teks Judul
              const Text(
                'DINOCO',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF15803D),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),

              // Tagline
              const Text(
                'Koneksi Digital untuk Membangun\nSiklus Alam Organik',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF6B7280),
                  height: 1.5,
                ),
              ),

              const Spacer(),

              // Di dalam build method, cari CustomButton:
              CustomButton(
                text: 'Masuk dengan Google',
                icon: Icons.g_mobiledata_rounded,
                onPressed: () async {
                  // 2. Timpa isi onPressed menjadi seperti ini:
                  print("Proses Login Google dimulai...");

                  // Panggil fungsi dari AuthService
                  final result = await AuthService().signInWithGoogle();

                  if (result.user != null) {
                    if (result.isNewUser) {
                      // TODO: Nanti arahkan ke Lengkapi Profil
                      print("User Baru! Harus lengkapi profil.");
                      // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LengkapiProfilScreen()));
                    } else {
                      // User Lama, langsung ke Home
                      print("User Lama. Langsung ke Home.");
                    }
                  } else {
                    // Tampilkan notifikasi/snackbar kalau batal atau gagal
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Login dibatalkan atau gagal'),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
