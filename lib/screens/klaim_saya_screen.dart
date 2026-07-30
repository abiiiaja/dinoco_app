import 'package:flutter/material.dart';

class KlaimSayaScreen extends StatelessWidget {
  const KlaimSayaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF0FDF4),
        appBar: AppBar(
          title: const Text('Klaim Saya', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          bottom: const TabBar(
            labelColor: Color(0xFF16A34A),
            unselectedLabelColor: Color(0xFF6B7280),
            indicatorColor: Color(0xFF16A34A),
            tabs: [
              Tab(text: 'Menunggu'),
              Tab(text: 'Diklaim'),
              Tab(text: 'Riwayat'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Menunggu
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildWaitingItem('Sisa Sayur, Ampas Kopi', '1.20 kg · Diajukan 30 menit lalu'),
                _buildWaitingItem('Daun & Ranting', '5.00 kg · Diajukan 2 jam lalu'),
              ],
            ),
            
            // Tab 2: Diklaim / Disetujui
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF16A34A), width: 1.5)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(width: 44, height: 44, decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(10)), child: const Center(child: Icon(Icons.check_box, color: Color(0xFF16A34A)))),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Sisa Nasi & Roti', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
                                Text('0.50 kg · Disetujui 1 jam lalu', style: TextStyle(fontSize: 11, color: Color(0xFF6B7280))),
                              ],
                            ),
                          ),
                          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(20)), child: const Text('Disetujui', style: TextStyle(color: Color(0xFF15803D), fontSize: 11, fontWeight: FontWeight.bold))),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(10)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('HUBUNGI PENYEDIA', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280))),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Container(width: 32, height: 32, decoration: const BoxDecoration(color: Color(0xFF059669), shape: BoxShape.circle), child: const Center(child: Text('SR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)))),
                                const SizedBox(width: 8),
                                const Text('Siti Rahayu (Penyedia)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(child: _buildContactBtn('WhatsApp', const Color(0xFF25D366))),
                                const SizedBox(width: 8),
                                Expanded(child: _buildContactBtn('Telegram', const Color(0xFF229ED9))),
                                const SizedBox(width: 8),
                                Expanded(child: _buildContactBtn('Line', const Color(0xFF00B900))),
                              ],
                            )
                          ],
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
            
            // Tab 3: Riwayat
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildHistoryItem('Kulit & Ampas Buah', '2.00 kg · 3 hari lalu', 'Selesai', true),
                _buildHistoryItem('Ampas Kelapa', '1.50 kg · 1 minggu lalu', 'Ditolak', false),
                _buildHistoryItem('Minyak Jelantah', '0.80 kg · 2 minggu lalu', 'Selesai', true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaitingItem(String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE5E7EB))),
      child: Row(
        children: [
          Container(width: 44, height: 44, decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(10)), child: const Center(child: Icon(Icons.hourglass_empty, color: Color(0xFFD97706)))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
              ],
            ),
          ),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(20)), child: const Text('Menunggu', style: TextStyle(color: Color(0xFFD97706), fontSize: 11, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _buildContactBtn(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
      child: Center(child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
    );
  }

  Widget _buildHistoryItem(String title, String subtitle, String status, bool isSuccess) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE5E7EB))),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(10)),
            child: Center(child: Icon(isSuccess ? Icons.check_box : Icons.cancel, color: isSuccess ? const Color(0xFF16A34A) : const Color(0xFFDC2626))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: isSuccess ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(20)),
            child: Text(status, style: TextStyle(color: isSuccess ? const Color(0xFF15803D) : const Color(0xFFDC2626), fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}