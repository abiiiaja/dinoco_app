import 'package:flutter/material.dart';
import 'detail_post_penyedia_screen.dart';

class PostinganSayaScreen extends StatefulWidget {
  const PostinganSayaScreen({super.key});

  @override
  State<PostinganSayaScreen> createState() => _PostinganSayaScreenState();
}

class _PostinganSayaScreenState extends State<PostinganSayaScreen> {
  // Data simulasi postingan agar bisa dipindah secara dinamis
  final List<Map<String, dynamic>> _listDiklaim = [
    {
      'title': 'Ampas Kopi/Teh',
      'subtitle': '0.30 kg · 1 hari lalu',
      'penampung': 'Budi S. (Penampung)',
    }
  ];

  final List<Map<String, dynamic>> _listSelesai = [
    {
      'title': 'Kulit & Ampas Buah',
      'subtitle': '2.00 kg · 3 hari lalu',
    },
    {
      'title': 'Cangkang Telur',
      'subtitle': '0.10 kg · 1 minggu lalu',
    }
  ];

  // Fungsi untuk menandai selesai dan memindahkannya ke tab Selesai
  void _tandaiSelesai(int index) {
    setState(() {
      final itemDipindahkan = _listDiklaim.removeAt(index);
      _listSelesai.insert(0, {
        'title': itemDipindahkan['title'],
        'subtitle': '${itemDipindahkan['subtitle'].toString().split('·')[0].trim()} · Baru saja',
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Postingan ditandai selesai dan dipindahkan!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF0FDF4),
        appBar: AppBar(
          title: const Text('Postingan Saya', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          bottom: const TabBar(
            labelColor: Color(0xFF16A34A),
            unselectedLabelColor: Color(0xFF6B7280),
            indicatorColor: Color(0xFF16A34A),
            tabs: [
              Tab(text: 'Tersedia'),
              Tab(text: 'Diklaim'),
              Tab(text: 'Selesai'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // --- Tab 1: Tersedia ---
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildPostItem(context, 'Sisa Sayur, Sisa Nasi', '1.20 kg · 2 jam lalu', false, 0),
                _buildPostItem(context, 'Daun & Ranting', '5.00 kg · 5 jam lalu', true, 2),
              ],
            ),

            // --- Tab 2: Diklaim (Interaktif dengan tombol Tandai Selesai) ---
            _listDiklaim.isEmpty
                ? const Center(child: Text('Belum ada postingan yang diklaim.', style: TextStyle(color: Color(0xFF6B7280))))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _listDiklaim.length,
                    itemBuilder: (context, index) {
                      final item = _listDiklaim[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Column(
                          children: [
                            Row(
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
                                      Text(item['title'], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
                                      const SizedBox(height: 4),
                                      Text(item['subtitle'], style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(20)),
                                  child: const Text('Diklaim', style: TextStyle(color: Color(0xFFD97706), fontSize: 11, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: const Color(0xFFF9FAFB), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE5E7EB))),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32, height: 32,
                                    decoration: const BoxDecoration(color: Color(0xFF16A34A), shape: BoxShape.circle),
                                    child: const Center(child: Text('BU', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(item['penampung'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => _tandaiSelesai(index),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF16A34A),
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                    child: const Text('Tandai Selesai', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      );
                    },
                  ),

            // --- Tab 3: Selesai ---
            _listSelesai.isEmpty
                ? const Center(child: Text('Belum ada postingan selesai.', style: TextStyle(color: Color(0xFF6B7280))))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _listSelesai.length,
                    itemBuilder: (context, index) {
                      final item = _listSelesai[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(10)),
                              child: const Icon(Icons.check, color: Color(0xFF16A34A), size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item['title'], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
                                  const SizedBox(height: 4),
                                  Text(item['subtitle'], style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(20)),
                              child: const Text('Selesai', style: TextStyle(color: Color(0xFF6B7280), fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostItem(BuildContext context, String title, String subtitle, bool hasClaim, int claimCount) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE5E7EB))),
      child: Column(
        children: [
          if (hasClaim)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: const BoxDecoration(color: Color(0xFFFEF3C7), borderRadius: BorderRadius.vertical(top: Radius.circular(13))),
              child: Text('⚠️ Ada $claimCount klaim menunggu persetujuan', style: const TextStyle(fontSize: 12, color: Color(0xFFD97706), fontWeight: FontWeight.bold)),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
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
                      Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                    ],
                  ),
                ),
                if (hasClaim)
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const DetailPostPenyediaScreen()));
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    child: const Text('Lihat Klaim', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  )
                else
                  Row(
                    children: [
                      Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.edit, size: 16, color: Color(0xFF16A34A))),
                      const SizedBox(width: 8),
                      Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.delete, size: 16, color: Color(0xFFDC2626))),
                    ],
                  )
              ],
            ),
          ),
        ],
      ),
    );
  }
}