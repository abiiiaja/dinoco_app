import 'package:flutter/material.dart';
import 'buat_postingan_screen.dart';
import '../widgets/bottom_nav_penampung.dart'; // Untuk ganti peran

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Selamat pagi 👋', style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
            const Text('Andi Pratama', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const BottomNavPenampung()));
              },
              icon: const Icon(Icons.swap_horiz, size: 16, color: Color(0xFF15803D)),
              label: const Text('Ganti Peran', style: TextStyle(color: Color(0xFF15803D), fontSize: 12, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDCFCE7),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Card Dampak Personal ---
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF16A34A), Color(0xFF059669)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('🌱 Dampak Personalmu', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 12),
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(color: Colors.white, fontSize: 14, height: 1.5, fontFamily: 'Inter'),
                      children: [
                        TextSpan(text: 'Berkat kamu, '),
                        TextSpan(text: '47 kg', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                        TextSpan(text: ' sampah organik kini bermanfaat, bukan lagi menumpuk begitu saja.'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Colors.white24, thickness: 1),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem('8', 'Postingan'),
                      _buildStatItem('6', 'Diklaim'),
                      _buildStatItem('4', 'Selesai'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // --- Tombol Buat Postingan ---
            ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const BuatPostinganScreen())),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Buat Postingan Baru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
            ),
            const SizedBox(height: 24),

            // --- List Postingan Terbaru ---
            const Text('Postingan Terbaru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
            const SizedBox(height: 12),
            _buildPostItem('Sisa Sayur, Ampas Kopi', '1.20 kg', '2 jam lalu', 'Tersedia', const Color(0xFFDCFCE7), const Color(0xFF15803D)),
            _buildPostItem('Daun & Ranting', '3.00 kg', '1 hari lalu', 'Diklaim', const Color(0xFFFEF3C7), const Color(0xFFD97706)),
            _buildPostItem('Sisa Nasi & Roti', '0.50 kg', '3 hari lalu', 'Selesai', const Color(0xFFF3F4F6), const Color(0xFF6B7280)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }

  Widget _buildPostItem(String title, String weight, String time, String status, Color bgStatus, Color textStatus) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE5E7EB))),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(10)),
            child: const Center(child: Text('🌿', style: TextStyle(fontSize: 20))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
                const SizedBox(height: 4),
                Text('$weight · $time', style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: bgStatus, borderRadius: BorderRadius.circular(20)),
            child: Text(status, style: TextStyle(color: textStatus, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}