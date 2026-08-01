import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'buat_postingan_screen.dart';
import '../services/postingan_service.dart';
import '../utils/format_util.dart';
import '../widgets/bottom_nav_penampung.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _ekstrakKategoriLabel(Map<String, dynamic> data) {
    final List<dynamic> rawKategoriBaru = data['kategori_sampah'] ?? [];
    final List<String> rawKategoriLama = List<String>.from(
      data['kategori'] ?? [],
    );
    final List<String> kategoriDisplay = [];

    if (rawKategoriBaru.isNotEmpty) {
      for (var itemCat in rawKategoriBaru) {
        if (itemCat is Map<String, dynamic>) {
          final baku = itemCat['kategori_baku'] as String? ?? '';
          final lainnya = itemCat['kategori_lainnya'] as String? ?? '';
          if (baku == 'Lainnya' && lainnya.isNotEmpty) {
            kategoriDisplay.add(lainnya);
          } else if (baku.isNotEmpty && baku != 'Lainnya') {
            kategoriDisplay.add(baku);
          }
        }
      }
    } else if (rawKategoriLama.isNotEmpty) {
      kategoriDisplay.addAll(rawKategoriLama);
    }
    return kategoriDisplay.isNotEmpty
        ? kategoriDisplay.join(', ')
        : 'Tanpa Kategori';
  }

  String? _getFotoUtama(Map<String, dynamic> data) {
    final List<dynamic> fotoUrls =
        data['foto_urls'] ?? data['foto_sampah'] ?? [];
    if (fotoUrls.isNotEmpty) return fotoUrls.first.toString();
    return null;
  }

  void _tampilkanBottomSheetPeran() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ganti Peran Aktif',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A2E1D),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pilih peran yang ingin kamu gunakan saat ini.',
                style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 20),
              _buildPilihanPeranSheet('Penyedia', Icons.eco, 'Penyedia Sampah'),
              const SizedBox(height: 12),
              _buildPilihanPeranSheet(
                'Penampung',
                Icons.recycling,
                'Penampung Sampah',
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPilihanPeranSheet(
    String namaPeran,
    IconData icon,
    String title,
  ) {
    bool isSelected = namaPeran == 'Penyedia';

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.pop(context);
        if (!isSelected) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const BottomNavPenampung()),
            (route) => false,
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFDCFCE7) : Colors.white,
          border: Border.all(
            color: isSelected
                ? const Color(0xFF16A34A)
                : const Color(0xFFE5E7EB),
            width: isSelected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? const Color(0xFF15803D)
                  : const Color(0xFF9CA3AF),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isSelected
                    ? const Color(0xFF15803D)
                    : const Color(0xFF1A2E1D),
              ),
            ),
            const Spacer(),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFF16A34A),
                size: 20,
              ),
          ],
        ),
      ),
    );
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
            String namaPengguna = currentUser?.displayName ?? 'Pengguna';
            if (snapshot.hasData && snapshot.data!.exists) {
              final userData = snapshot.data!.data() as Map<String, dynamic>;
              namaPengguna = userData['nama'] ?? namaPengguna;
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Selamat pagi 👋',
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
              onPressed: _tampilkanBottomSheetPeran,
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
      // BUNGKUS SELURUH BODY DENGAN STREAM BUILDER POSTINGAN
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: PostinganService().streamPostinganSaya(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF16A34A)),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          // Logika menghitung dampak & statistik
          double totalKg = 0;
          int totalPostingan = docs.length;
          int countDiklaim = 0;
          int countSelesai = 0;

          for (var doc in docs) {
            final data = doc.data();
            final status = data['status'] ?? 'Tersedia';
            if (status == 'Selesai') {
              totalKg += (data['berat_kg'] as num?)?.toDouble() ?? 0.0;
              countSelesai++;
            } else if (status == 'Diklaim') {
              countDiklaim++;
            }
          }

          // Format angka desimal agar cantik
          String formatKg = totalKg
              .toStringAsFixed(2)
              .replaceAll(RegExp(r"([.]*0+)(?!.*\d)"), "");

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- Card Dampak Personal ---
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF16A34A), Color(0xFF059669)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '🌱 Dampak Personalmu',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      RichText(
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
                              text: '$formatKg kg',
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const TextSpan(
                              text:
                                  ' sampah organik kini bermanfaat, bukan lagi menumpuk begitu saja.',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Divider(color: Colors.white24, thickness: 1),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(
                            totalPostingan.toString(),
                            'Postingan',
                          ),
                          _buildStatItem(countDiklaim.toString(), 'Diklaim'),
                          _buildStatItem(countSelesai.toString(), 'Selesai'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // --- Tombol Buat Postingan ---
                ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BuatPostinganScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text(
                    'Buat Postingan Baru',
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
                const SizedBox(height: 24),

                // --- List Postingan Terbaru ---
                const Text(
                  'Postingan Terbaru',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A2E1D),
                  ),
                ),
                const SizedBox(height: 12),

                if (docs.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text(
                        'Belum ada postingan yang dibuat.',
                        style: TextStyle(color: Color(0xFF6B7280)),
                      ),
                    ),
                  )
                else
                  Column(
                    // Ambil maksimal 5 postingan terbaru untuk di beranda
                    children: docs.take(5).map((doc) {
                      final data = doc.data();
                      final title = _ekstrakKategoriLabel(data);
                      final weight = '${data['berat_kg'] ?? 0} kg';

                      final waktuPosting =
                          (data['waktu_dibuat'] ??
                                  data['waktu_posting'] as Timestamp?)
                              ?.toDate();
                      final time = waktuPosting != null
                          ? FormatUtil.waktuLalu(waktuPosting)
                          : 'Baru saja';

                      final status = data['status'] ?? 'Tersedia';
                      final imageUrl = _getFotoUtama(data);

                      Color bgStatus;
                      Color textStatus;

                      if (status == 'Tersedia') {
                        bgStatus = const Color(0xFFDCFCE7);
                        textStatus = const Color(0xFF15803D);
                      } else if (status == 'Diklaim') {
                        bgStatus = const Color(0xFFFEF3C7);
                        textStatus = const Color(0xFFD97706);
                      } else if (status == 'Selesai') {
                        bgStatus = const Color(0xFFF3F4F6);
                        textStatus = const Color(0xFF6B7280);
                      } else {
                        bgStatus = const Color(0xFFE5E7EB);
                        textStatus = const Color(0xFF4B5563);
                      }

                      return _buildPostItem(
                        title,
                        weight,
                        time,
                        status,
                        bgStatus,
                        textStatus,
                        imageUrl,
                      );
                    }).toList(),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildPostItem(
    String title,
    String weight,
    String time,
    String status,
    Color bgStatus,
    Color textStatus,
    String? imageUrl,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(10),
              image: imageUrl != null && imageUrl.isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(imageUrl),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: imageUrl != null && imageUrl.isNotEmpty
                ? null
                : const Center(
                    child: Text('🌿', style: TextStyle(fontSize: 20)),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A2E1D),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '$weight · $time',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: bgStatus,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: textStatus,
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
