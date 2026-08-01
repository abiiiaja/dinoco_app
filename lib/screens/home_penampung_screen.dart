import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'list_postingan_screen.dart';
import '../widgets/bottom_nav_penyedia.dart';

class HomePenampungScreen extends StatelessWidget {
  const HomePenampungScreen({super.key});

  // Fungsi untuk menarik detail "berat_kg" dari setiap klaim yang selesai
  Future<double> _hitungTotalKgPenampung(
    List<QueryDocumentSnapshot> klaimSelesai,
  ) async {
    double total = 0;
    for (var doc in klaimSelesai) {
      final data = doc.data() as Map<String, dynamic>;
      final postinganId = data['id_postingan'];
      if (postinganId != null) {
        try {
          final postDoc = await FirebaseFirestore.instance
              .collection('postingan')
              .doc(postinganId)
              .get();
          if (postDoc.exists) {
            final postData = postDoc.data() as Map<String, dynamic>;
            total += (postData['berat_kg'] as num?)?.toDouble() ?? 0.0;
          }
        } catch (e) {
          debugPrint("Error get postingan weight: $e");
        }
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        title: StreamBuilder<DocumentSnapshot>(
          stream: currentUser != null
              ? FirebaseFirestore.instance
                    .collection('users')
                    .doc(currentUser.uid)
                    .snapshots()
              : null,
          builder: (context, snapshot) {
            String namaPengguna = currentUser?.displayName ?? 'Penampung';
            if (snapshot.hasData && snapshot.data!.exists) {
              final userData = snapshot.data!.data() as Map<String, dynamic>;
              namaPengguna = userData['nama'] ?? namaPengguna;
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Halo Penampung 👋',
                  style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                ),
                Text(
                  namaPengguna,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A2E1D),
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BottomNavPenyedia(),
                  ),
                );
              },
              icon: const Icon(
                Icons.swap_horiz,
                size: 16,
                color: Color(0xFF15803D),
              ),
              label: const Text(
                'Ganti Peran',
                style: TextStyle(
                  color: Color(0xFF15803D),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDCFCE7),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
      // BUNGKUS SELURUH BODY DENGAN STREAM BUILDER KLAIM
      body: StreamBuilder<QuerySnapshot>(
        stream: currentUser != null
            ? FirebaseFirestore.instance
                  .collection('klaim')
                  .where('id_penampung', isEqualTo: currentUser.uid)
                  .snapshots()
            : null,
        builder: (context, snapshot) {
          int klaimAktif = 0;
          List<QueryDocumentSnapshot> klaimSelesaiDocs = [];

          if (snapshot.hasData) {
            for (var doc in snapshot.data!.docs) {
              final status = doc['status'];
              if (status == 'Disetujui' || status == 'Menunggu') {
                klaimAktif++;
              } else if (status == 'Selesai') {
                klaimSelesaiDocs.add(doc);
              }
            }
          }

          int klaimSelesaiCount = klaimSelesaiDocs.length;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // --- Card Dampak Personal (Hijau Gelap) ---
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF065F46), Color(0xFF047857)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '♻️ Dampak Personalmu',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      // Gunakan FutureBuilder untuk mengambil dan menjumlahkan semua berat sampah dari klaim yang selesai
                      FutureBuilder<double>(
                        future: _hitungTotalKgPenampung(klaimSelesaiDocs),
                        builder: (context, kgSnapshot) {
                          String totalKgText = '...';
                          if (kgSnapshot.hasData) {
                            totalKgText = kgSnapshot.data!
                                .toStringAsFixed(2)
                                .replaceAll(RegExp(r"([.]*0+)(?!.*\d)"), "");
                          }
                          return RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                height: 1.5,
                                fontFamily: 'Inter',
                              ),
                              children: [
                                const TextSpan(text: 'Berkat kamu, '),
                                TextSpan(
                                  text: '$totalKgText kg',
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const TextSpan(
                                  text:
                                      ' sampah organik tidak berakhir sia-sia.',
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // --- Tombol Cari Sampah ---
                ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ListPostinganScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.search, color: Colors.white),
                  label: const Text(
                    'Cari Sampah Organik',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                ),
                const SizedBox(height: 16),

                // --- Grid Stats (Real-time dari perhitungan di atas) ---
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        klaimAktif.toString(),
                        'Klaim Aktif',
                        'Diklaim',
                        const Color(0xFFFEF3C7),
                        const Color(0xFFD97706),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        klaimSelesaiCount.toString(),
                        'Klaim Selesai',
                        'Riwayat',
                        const Color(0xFFDCFCE7),
                        const Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(
    String number,
    String title,
    String tag,
    Color bgTag,
    Color textTag,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A2E1D),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: bgTag,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              tag,
              style: TextStyle(
                color: textTag,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
