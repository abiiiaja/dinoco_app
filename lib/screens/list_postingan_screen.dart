import 'package:flutter/material.dart';
import 'detail_post_penampung_screen.dart';

class ListPostinganScreen extends StatelessWidget {
  const ListPostinganScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        title: const Text('Cari Sampah', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Color(0xFF1A2E1D)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB)))),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(color: const Color(0xFFF9FAFB), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE5E7EB))),
                    child: const TextField(
                      decoration: InputDecoration(
                        icon: Icon(Icons.search, color: Color(0xFF9CA3AF), size: 20),
                        hintText: 'Cari kategori...',
                        hintStyle: TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(color: const Color(0xFFF9FAFB), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE5E7EB))),
                  child: const Row(
                    children: [
                      Icon(Icons.filter_alt_outlined, color: Color(0xFF6B7280), size: 18),
                      SizedBox(width: 6),
                      Text('Filter', style: TextStyle(color: Color(0xFF6B7280), fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Diurutkan berdasarkan jarak terdekat · 4 postingan tersedia', style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
            const SizedBox(height: 12),
            _buildListItem(context, ['Sisa Sayur', 'Kulit & Ampas Buah'], '2.50 kg', '0.8 km', '1 jam lalu'),
            _buildListItem(context, ['Ampas Kopi/Teh'], '0.30 kg', '1.2 km', '3 jam lalu'),
            _buildListItem(context, ['Daun & Ranting', 'Sekam/Dedak Padi'], '8.00 kg', '2.1 km', '5 jam lalu'),
            _buildListItem(context, ['Sisa Nasi & Roti'], '1.00 kg', '3.4 km', '1 hari lalu'),
          ],
        ),
      ),
    );
  }

  Widget _buildListItem(BuildContext context, List<String> categories, String weight, String distance, String time) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DetailPostPenampungScreen())),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE5E7EB))),
        child: Row(
          children: [
            Container(
              width: 70, height: 70,
              decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(10)),
              child: const Center(child: Text('🌿', style: TextStyle(fontSize: 28))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6, runSpacing: 6,
                    children: categories.map((c) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(20)),
                      child: Text(c, style: const TextStyle(color: Color(0xFF15803D), fontSize: 10, fontWeight: FontWeight.bold)),
                    )).toList(),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.scale, size: 12, color: Color(0xFFD97706)),
                      const SizedBox(width: 4),
                      Text(weight, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
                      const SizedBox(width: 10),
                      const Icon(Icons.location_on, size: 12, color: Color(0xFFE11D48)),
                      const SizedBox(width: 4),
                      Text(distance, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
                      const SizedBox(width: 10),
                      const Icon(Icons.access_time, size: 12, color: Color(0xFF6B7280)),
                      const SizedBox(width: 4),
                      Text(time, style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280))),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
          ],
        ),
      ),
    );
  }
}