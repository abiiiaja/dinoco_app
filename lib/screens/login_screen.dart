import 'package:flutter/material.dart';
import '../widgets/custom_button.dart';
import 'home_screen.dart';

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
              
              // Tombol Login Google dari custom_button.dart
              CustomButton(
                text: 'Masuk dengan Google',
                icon: Icons.g_mobiledata_rounded, // Icon sementara untuk Google
                onPressed: () {
                  // TODO: Panggil fungsi Firebase Auth Login with Google di sini
                  print("Tombol Login Ditekan");
                  // Contoh navigasi (nanti diarahkan ke Lengkapi Profil / Home):
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
                },
              ),
              const SizedBox(height: 24),
              
              // Teks Syarat & Ketentuan
              const Text(
                'Dengan masuk, Anda menyetujui Syarat & Ketentuan',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF9CA3AF),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}