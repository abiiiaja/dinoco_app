import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'detail_post_penyedia_screen.dart';
import '../services/postingan_service.dart';
import '../utils/format_util.dart';
import 'edit_postingan_screen.dart';

class PostinganSayaScreen extends StatefulWidget {
  const PostinganSayaScreen({super.key});

  @override
  State<PostinganSayaScreen> createState() => _PostinganSayaScreenState();
}

class _PostinganSayaScreenState extends State<PostinganSayaScreen> {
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

  Future<void> _tandaiSelesai(String docId) async {
    try {
      await FirebaseFirestore.instance
          .collection('postingan')
          .doc(docId)
          .update({'status': 'Selesai'});

      final klaimSnap = await FirebaseFirestore.instance
          .collection('klaim')
          .where('id_postingan', isEqualTo: docId)
          .where('status', isEqualTo: 'Disetujui')
          .get();

      for (var doc in klaimSnap.docs) {
        await doc.reference.update({'status': 'Selesai'});
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Postingan berhasil ditandai selesai! ✅'),
            backgroundColor: Color(0xFF16A34A),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengubah status: $e'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    }
  }

  Future<void> _sembunyikanPostingan(String docId) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Tarik Postingan?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Untuk mengedit, postingan ini akan ditarik sementara dari publik dan statusnya menjadi "Disembunyikan".',
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFF6B7280)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Tarik & Edit',
              style: TextStyle(
                color: Color(0xFFD97706),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      await FirebaseFirestore.instance
          .collection('postingan')
          .doc(docId)
          .update({'status': 'Disembunyikan'});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Postingan disembunyikan. Silakan lanjutkan mengedit.',
            ),
            backgroundColor: Color(0xFF6B7280),
          ),
        );
      }
    }
  }

  Future<void> _hapusPostingan(String docId) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Hapus Postingan?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text('Postingan ini akan dihapus secara permanen.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFF6B7280)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Hapus',
              style: TextStyle(
                color: Color(0xFFDC2626),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      await FirebaseFirestore.instance
          .collection('postingan')
          .doc(docId)
          .delete();
    }
  }

  Future<void> _bukaKontak(String tipe, String data) async {
    String urlString = '';
    if (tipe == 'WA') {
      String hp = data;
      if (hp.startsWith('0')) hp = '62${hp.substring(1)}';
      urlString = 'https://wa.me/$hp';
    } else if (tipe == 'TG') {
      urlString = 'https://t.me/${data.replaceAll('@', '')}';
    } else if (tipe == 'LINE') {
      urlString = 'https://line.me/ti/p/~$data';
    }

    final url = Uri.parse(urlString);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Widget _buildImage(String? imageUrl, {double size = 44}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFDCFCE7),
        borderRadius: BorderRadius.circular(10),
        image: imageUrl != null && imageUrl.isNotEmpty
            ? DecorationImage(image: NetworkImage(imageUrl), fit: BoxFit.cover)
            : null,
      ),
      child: imageUrl != null && imageUrl.isNotEmpty
          ? null
          : Center(
              child: Text('🌿', style: TextStyle(fontSize: size * 0.45)),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF0FDF4),
        appBar: AppBar(
          title: const Text(
            'Postingan Saya',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A2E1D),
            ),
          ),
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

        body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: PostinganService().streamPostinganSaya(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF16A34A)),
              );
            }
            if (snapshot.hasError) {
              return Center(
                child: Text('Terjadi kesalahan: ${snapshot.error}'),
              );
            }

            final allDocs = snapshot.data?.docs ?? [];

            final docTersedia = allDocs
                .where(
                  (d) =>
                      d.data()['status'] == 'Tersedia' ||
                      d.data()['status'] == 'Disembunyikan',
                )
                .toList();

            final docDiklaim = allDocs
                .where((d) => d.data()['status'] == 'Diklaim')
                .toList();
            final docSelesai = allDocs
                .where((d) => d.data()['status'] == 'Selesai')
                .toList();

            return TabBarView(
              children: [
                docTersedia.isEmpty
                    ? const Center(
                        child: Text(
                          'Belum ada postingan tersedia.',
                          style: TextStyle(color: Color(0xFF6B7280)),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: docTersedia.length,
                        itemBuilder: (context, index) {
                          final doc = docTersedia[index];
                          final data = doc.data();

                          final title = _ekstrakKategoriLabel(data);
                          final berat = data['berat_kg']?.toString() ?? '0';
                          final status = data['status'] ?? 'Tersedia';
                          final waktuPosting =
                              (data['waktu_dibuat'] ??
                                      data['waktu_posting'] as Timestamp?)
                                  ?.toDate();
                          final waktuLalu = waktuPosting != null
                              ? FormatUtil.waktuLalu(waktuPosting)
                              : 'Baru saja';
                          final fotoUtama = _getFotoUtama(data);

                          return StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('klaim')
                                .where('id_postingan', isEqualTo: doc.id)
                                .where('status', isEqualTo: 'Menunggu')
                                .snapshots(),
                            builder: (context, klaimSnapshot) {
                              final claimCount =
                                  klaimSnapshot.data?.docs.length ?? 0;
                              final hasClaim = claimCount > 0;

                              return _buildPostItem(
                                context,
                                doc.id,
                                title,
                                '$berat kg · $waktuLalu',
                                hasClaim,
                                claimCount,
                                fotoUtama,
                                data,
                                status,
                              );
                            },
                          );
                        },
                      ),

                docDiklaim.isEmpty
                    ? const Center(
                        child: Text(
                          'Belum ada postingan yang diklaim.',
                          style: TextStyle(color: Color(0xFF6B7280)),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: docDiklaim.length,
                        itemBuilder: (context, index) {
                          final doc = docDiklaim[index];
                          final data = doc.data();

                          final title = _ekstrakKategoriLabel(data);
                          final berat = data['berat_kg']?.toString() ?? '0';
                          final waktuPosting =
                              (data['waktu_dibuat'] ??
                                      data['waktu_posting'] as Timestamp?)
                                  ?.toDate();
                          final waktuLalu = waktuPosting != null
                              ? FormatUtil.waktuLalu(waktuPosting)
                              : 'Baru saja';
                          final fotoUtama = _getFotoUtama(data);

                          return FutureBuilder<QuerySnapshot>(
                            future: FirebaseFirestore.instance
                                .collection('klaim')
                                .where('id_postingan', isEqualTo: doc.id)
                                .where('status', isEqualTo: 'Disetujui')
                                .limit(1)
                                .get(),
                            builder: (context, klaimSnap) {
                              if (!klaimSnap.hasData ||
                                  klaimSnap.data!.docs.isEmpty) {
                                return _buildDiklaimCard(
                                  doc.id,
                                  title,
                                  berat,
                                  waktuLalu,
                                  fotoUtama,
                                  "Memuat data...",
                                );
                              }

                              final klaimData =
                                  klaimSnap.data!.docs.first.data()
                                      as Map<String, dynamic>;
                              final idPenampung = klaimData['id_penampung'];

                              return FutureBuilder<DocumentSnapshot>(
                                future: FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(idPenampung)
                                    .get(),
                                builder: (context, userSnap) {
                                  final userData =
                                      userSnap.data?.data()
                                          as Map<String, dynamic>?;
                                  final namaPenampung =
                                      userData?['nama'] ?? 'Penampung';

                                  // Menarik URL Foto Penampung dari Firestore
                                  final photoUrl =
                                      userData?['photoUrl'] ??
                                      userData?['photo_url'];

                                  final noHp = userData?['nomor_hp'] as String?;
                                  final tgId =
                                      userData?['telegram_id'] as String?;
                                  final lineId =
                                      userData?['line_id'] as String?;

                                  return _buildDiklaimCard(
                                    doc.id,
                                    title,
                                    berat,
                                    waktuLalu,
                                    fotoUtama,
                                    namaPenampung,
                                    penampungPhotoUrl: photoUrl,
                                    noHp: noHp,
                                    tgId: tgId,
                                    lineId: lineId,
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),

                docSelesai.isEmpty
                    ? const Center(
                        child: Text(
                          'Belum ada postingan selesai.',
                          style: TextStyle(color: Color(0xFF6B7280)),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: docSelesai.length,
                        itemBuilder: (context, index) {
                          final doc = docSelesai[index];
                          final data = doc.data();

                          final title = _ekstrakKategoriLabel(data);
                          final berat = data['berat_kg']?.toString() ?? '0';
                          final waktuPosting =
                              (data['waktu_dibuat'] ??
                                      data['waktu_posting'] as Timestamp?)
                                  ?.toDate();
                          final waktuLalu = waktuPosting != null
                              ? FormatUtil.waktuLalu(waktuPosting)
                              : 'Selesai';
                          final fotoUtama = _getFotoUtama(data);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFE5E7EB),
                              ),
                            ),
                            child: Row(
                              children: [
                                _buildImage(fotoUtama, size: 44),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                        '$berat kg · $waktuLalu',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3F4F6),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'Selesai',
                                    style: TextStyle(
                                      color: Color(0xFF6B7280),
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPostItem(
    BuildContext context,
    String docId,
    String title,
    String subtitle,
    bool hasClaim,
    int claimCount,
    String? imageUrl,
    Map<String, dynamic> data,
    String status,
  ) {
    final bool isHidden = status == 'Disembunyikan';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          if (hasClaim)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: const BoxDecoration(
                color: Color(0xFFFEF3C7),
                borderRadius: BorderRadius.vertical(top: Radius.circular(13)),
              ),
              child: Text(
                '⚠️ Ada $claimCount klaim menunggu persetujuan',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFFD97706),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

          if (isHidden)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: hasClaim
                    ? BorderRadius.zero
                    : const BorderRadius.vertical(top: Radius.circular(13)),
              ),
              child: const Text(
                '👁️ Disembunyikan (Sedang diedit)',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF4B5563),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _buildImage(imageUrl, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isHidden
                              ? const Color(0xFF6B7280)
                              : const Color(0xFF1A2E1D),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasClaim)
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailPostPenyediaScreen(
                            postinganId: docId,
                            postinganData: data,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF16A34A),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Lihat Klaim',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else
                  Row(
                    children: [
                      InkWell(
                        onTap: () {
                          if (isHidden) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EditPostinganScreen(
                                  postinganId: docId,
                                  postinganData: data,
                                ),
                              ),
                            );
                          } else {
                            _sembunyikanPostingan(docId);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.edit,
                            size: 16,
                            color: Color(0xFF16A34A),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => _hapusPostingan(docId),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.delete,
                            size: 16,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiklaimCard(
    String docId,
    String title,
    String berat,
    String waktuLalu,
    String? imageUrl,
    String penampung, {
    String? penampungPhotoUrl,
    String? noHp,
    String? tgId,
    String? lineId,
  }) {
    final hasWA = noHp != null && noHp.isNotEmpty;
    final hasTG = tgId != null && tgId.isNotEmpty;
    final hasLine = lineId != null && lineId.isNotEmpty;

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
              _buildImage(imageUrl, size: 44),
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
                      '$berat kg · $waktuLalu',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Diklaim',
                  style: TextStyle(
                    color: Color(0xFFD97706),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: const Color(0xFF16A34A),
                        shape: BoxShape.circle,
                        image: penampungPhotoUrl != null
                            ? DecorationImage(
                                image: NetworkImage(penampungPhotoUrl),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: penampungPhotoUrl == null
                          ? Center(
                              child: Text(
                                penampung.isNotEmpty
                                    ? penampung[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        penampung,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A2E1D),
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => _tandaiSelesai(docId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Tandai Selesai',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                if (hasWA || hasTG || hasLine) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (hasWA)
                        Expanded(
                          child: _buildContactBtn(
                            'WA',
                            const Color(0xFFDCFCE7),
                            const Color(0xFF15803D),
                            () => _bukaKontak('WA', noHp),
                          ),
                        ),
                      if (hasWA && (hasTG || hasLine)) const SizedBox(width: 8),
                      if (hasTG)
                        Expanded(
                          child: _buildContactBtn(
                            'TG',
                            const Color(0xFFDBEAFE),
                            const Color(0xFF1D4ED8),
                            () => _bukaKontak('TG', tgId),
                          ),
                        ),
                      if ((hasWA || hasTG) && hasLine) const SizedBox(width: 8),
                      if (hasLine)
                        Expanded(
                          child: _buildContactBtn(
                            'LINE',
                            const Color(0xFFDCFCE7),
                            const Color(0xFF065F46),
                            () => _bukaKontak('LINE', lineId),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactBtn(
    String label,
    Color bgColor,
    Color textColor,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
