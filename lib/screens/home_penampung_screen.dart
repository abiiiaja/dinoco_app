import 'package:flutter/material.dart';
import 'list_postingan_screen.dart';
import '../globals.dart'; 

class HomePenampungScreen extends StatelessWidget {
  const HomePenampungScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        automaticallyImplyLeading: false, 
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Halo Penampung 👋', style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
            Text(globalNama, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
          ],
        ),
        // Bagian actions (Tombol Ganti Peran) sudah dihapus
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // --- Card Dampak Personal (Hijau Gelap) ---
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF065F46), Color(0xFF047857)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('♻️ Dampak Personalmu', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 12),
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(color: Colors.white, fontSize: 14, height: 1.5, fontFamily: 'Inter'),
                      children: [
                        TextSpan(text: 'Berkat kamu, '),
                        TextSpan(text: '23 kg', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                        TextSpan(text: ' sampah organik tidak berakhir sia-sia.'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // --- Tombol Cari Sampah ---
            ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ListPostinganScreen())),
              icon: const Icon(Icons.search, color: Colors.white),
              label: const Text('Cari Sampah Organik', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
            ),
            const SizedBox(height: 16),

            // --- Grid Stats ---
            Row(
              children: [
                Expanded(child: _buildStatCard('3', 'Klaim Aktif', 'Diklaim', const Color(0xFFFEF3C7), const Color(0xFFD97706))),
                const SizedBox(width: 12),
                Expanded(child: _buildStatCard('12', 'Klaim Selesai', 'Riwayat', const Color(0xFFDCFCE7), const Color(0xFF15803D))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String number, String title, String tag, Color bgTag, Color textTag) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE5E7EB))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(number, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF1A2E1D))),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: bgTag, borderRadius: BorderRadius.circular(20)),
            child: Text(tag, style: TextStyle(color: textTag, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}