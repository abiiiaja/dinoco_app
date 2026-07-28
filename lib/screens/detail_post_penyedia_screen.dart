import 'package:flutter/material.dart';

class DetailPostPenyediaScreen extends StatelessWidget {
  const DetailPostPenyediaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        title: const Text('Detail Postingan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Color(0xFF1A2E1D)),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(color: const Color(0xFFE5E7EB), height: 1)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Info Postingan ---
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 120,
                    decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(10)),
                    child: const Center(child: Text('🌿', style: TextStyle(fontSize: 48))),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildTag('Sisa Sayur'),
                      const SizedBox(width: 8),
                      _buildTag('Ampas Kopi/Teh'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      Icon(Icons.scale, size: 14, color: Color(0xFFD97706)),
                      SizedBox(width: 4),
                      Text('1.20 kg', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
                      SizedBox(width: 16),
                      Icon(Icons.access_time, size: 14, color: Color(0xFF6B7280)),
                      SizedBox(width: 4),
                      Text('2 jam lalu', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // --- Daftar Klaim Masuk ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Klaim Masuk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(20)),
                  child: const Text('3 penampung', style: TextStyle(color: Color(0xFFD97706), fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Card Klaim 1
            _buildClaimCard('BU', 'Budi Santoso', '30 menit lalu', const Color(0xFF16A34A), hasWA: true, hasTG: true, hasLine: false),
            // Card Klaim 2
            _buildClaimCard('SI', 'Siti Rahayu', '1 jam lalu', const Color(0xFF059669), hasWA: true, hasTG: false, hasLine: true),
            // Card Klaim 3
            _buildClaimCard('AH', 'Ahmad F.', '2 jam lalu', const Color(0xFF047857), hasWA: true, hasTG: false, hasLine: false),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: const TextStyle(color: Color(0xFF15803D), fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildClaimCard(String initials, String name, String time, Color avatarColor, {required bool hasWA, required bool hasTG, required bool hasLine}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE5E7EB))),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: avatarColor, shape: BoxShape.circle),
                child: Center(child: Text(initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
                    Text('Mengajukan klaim $time', style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (hasWA) Expanded(child: _buildContactBtn('WA', const Color(0xFFDCFCE7), const Color(0xFF15803D))),
              if (hasWA && (hasTG || hasLine)) const SizedBox(width: 8),
              if (hasTG) Expanded(child: _buildContactBtn('TG', const Color(0xFFDBEAFE), const Color(0xFF1D4ED8))),
              if (hasLine) Expanded(child: _buildContactBtn('LINE', const Color(0xFFDCFCE7), const Color(0xFF065F46))),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white, elevation: 0, padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: const Text('✓ Setujui Klaim Ini', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildContactBtn(String label, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(8)),
      child: Center(child: Text(label, style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.bold))),
    );
  }
}