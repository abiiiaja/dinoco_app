import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'detail_post_penampung_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class KlaimSayaScreen extends StatefulWidget {
  const KlaimSayaScreen({super.key});

  @override
  State<KlaimSayaScreen> createState() => _KlaimSayaScreenState();
}

class _KlaimSayaScreenState extends State<KlaimSayaScreen> {
  final String? _currentUid = FirebaseAuth.instance.currentUser?.uid;

  // Fungsi untuk membatalkan klaim yang masih berstatus 'Menunggu'
  Future<void> _batalkanKlaim(String klaimId) async {
    // Memunculkan dialog konfirmasi terlebih dahulu
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Batalkan Klaim?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Apakah Anda yakin ingin membatalkan pengajuan klaim ini?',
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Tidak',
              style: TextStyle(color: Color(0xFF6B7280)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Ya, Batalkan',
              style: TextStyle(
                color: Color(0xFFDC2626),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      // Mengubah status dokumen tanpa menghapusnya
      await FirebaseFirestore.instance.collection('klaim').doc(klaimId).update({
        'status': 'Dibatalkan',
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Klaim berhasil dibatalkan.'),
            backgroundColor: Color(0xFF6B7280),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membatalkan klaim: $e'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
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

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF0FDF4),
        appBar: AppBar(
          title: const Text(
            'Klaim Saya',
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
              Tab(text: 'Menunggu'),
              Tab(text: 'Diklaim'),
              Tab(text: 'Riwayat'),
            ],
          ),
        ),
        body: _currentUid == null
            ? const Center(child: Text('Silakan login terlebih dahulu.'))
            : StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('klaim')
                    .where('id_penampung', isEqualTo: _currentUid)
                    .orderBy('waktu_klaim', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF16A34A),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Terjadi kesalahan: ${snapshot.error}'),
                    );
                  }

                  final klaimDocs = snapshot.data?.docs ?? [];

                  final listMenunggu = klaimDocs
                      .where((doc) => doc['status'] == 'Menunggu')
                      .toList();
                  final listDisetujui = klaimDocs
                      .where((doc) => doc['status'] == 'Disetujui')
                      .toList();

                  // Menambahkan 'Dibatalkan' ke dalam filter tab riwayat
                  final listRiwayat = klaimDocs
                      .where(
                        (doc) =>
                            doc['status'] == 'Ditolak' ||
                            doc['status'] == 'Selesai' ||
                            doc['status'] == 'Dibatalkan',
                      )
                      .toList();

                  return TabBarView(
                    children: [
                      _buildListTab(listMenunggu, _buildWaitingItem),
                      _buildListTab(listDisetujui, _buildApprovedItem),
                      _buildListTab(listRiwayat, _buildHistoryItem),
                    ],
                  );
                },
              ),
      ),
    );
  }

  Widget _buildListTab(
    List<QueryDocumentSnapshot> docs,
    Widget Function(QueryDocumentSnapshot) itemBuider,
  ) {
    if (docs.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada data di sini.',
          style: TextStyle(color: Color(0xFF6B7280)),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        return itemBuider(docs[index]);
      },
    );
  }

  String _getKategoriUtama(Map<String, dynamic>? data) {
    if (data == null || data['kategori_sampah'] == null) {
      return 'Tanpa Kategori';
    }
    final List<dynamic> kategori = data['kategori_sampah'];
    if (kategori.isEmpty) return 'Tanpa Kategori';

    final firstItem = kategori[0];
    if (firstItem is Map) {
      return firstItem['kategori_baku'] == 'Lainnya'
          ? firstItem['kategori_lainnya'] ?? 'Lainnya'
          : firstItem['kategori_baku'] ?? 'Tanpa Kategori';
    }
    return firstItem.toString();
  }

  // FUNGSI DIPERBARUI: Menambahkan parameter isClickable
  Widget _buildItemWithPostingan(
    QueryDocumentSnapshot klaimDoc,
    Widget Function(Map<String, dynamic> postinganData) childBuilder, {
    bool isClickable = true,
  }) {
    final postinganId = klaimDoc['id_postingan'];

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('postingan')
          .doc(postinganId)
          .get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Center(
              child: LinearProgressIndicator(color: Color(0xFFDCFCE7)),
            ),
          );
        }

        final postinganData = snapshot.data!.data() as Map<String, dynamic>?;

        if (postinganData == null) {
          return const SizedBox.shrink();
        }

        // Simpan widget konten ke dalam variabel
        final Widget content = childBuilder(postinganData);

        // Jika tidak boleh diklik, langsung kembalikan konten tanpa InkWell
        if (!isClickable) {
          return content;
        }

        // Jika boleh diklik, bungkus dengan InkWell
        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailPostPenampungScreen(
                  postinganId: postinganId,
                  postinganData: postinganData,
                  jarakString: 'Lihat Peta',
                ),
              ),
            );
          },
          child: content,
        );
      },
    );
  }

  // --- Desain Item: Menunggu ---
  Widget _buildWaitingItem(QueryDocumentSnapshot klaimDoc) {
    return _buildItemWithPostingan(klaimDoc, (postinganData) {
      final kategori = _getKategoriUtama(postinganData);
      final berat = postinganData['berat_kg']?.toString() ?? '0';
      final klaimId = klaimDoc.id;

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
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.hourglass_empty,
                      color: Color(0xFFD97706),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        kategori,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A2E1D),
                        ),
                      ),
                      Text(
                        '$berat kg · Menunggu Persetujuan',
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
                    'Menunggu',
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
            const Divider(height: 1, color: Color(0xFFE5E7EB)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _batalkanKlaim(klaimId),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFDC2626),
                  side: const BorderSide(color: Color(0xFFDC2626)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                child: const Text(
                  'Batalkan Klaim',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  // --- Desain Item: Disetujui (Diklaim) ---
  Widget _buildApprovedItem(QueryDocumentSnapshot klaimDoc) {
    return _buildItemWithPostingan(klaimDoc, (postinganData) {
      final kategori = _getKategoriUtama(postinganData);
      final berat = postinganData['berat_kg']?.toString() ?? '0';
      final uidPenyedia = postinganData['uid_penyedia'];

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF16A34A), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: Icon(Icons.check_box, color: Color(0xFF16A34A)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        kategori,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A2E1D),
                        ),
                      ),
                      Text(
                        '$berat kg · Silakan Ambil',
                        style: const TextStyle(
                          fontSize: 11,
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
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Disetujui',
                    style: TextStyle(
                      color: Color(0xFF15803D),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection('users')
                  .doc(uidPenyedia)
                  .get(),
              builder: (context, userSnap) {
                if (!userSnap.hasData) {
                  return const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  );
                }

                final userData =
                    userSnap.data!.data() as Map<String, dynamic>? ?? {};
                final namaPenyedia = userData['nama'] ?? 'Penyedia';

                // Menerapkan penarikan foto profil Google dari database
                final photoUrl = userData['photoUrl'] ?? userData['photo_url'];

                // Mengecek eksistensi tiap-tiap kontak
                final noHp = userData['nomor_hp'] as String?;
                final tgId = userData['telegram_id'] as String?;
                final lineId = userData['line_id'] as String?;

                final hasWA = noHp != null && noHp.isNotEmpty;
                final hasTG = tgId != null && tgId.isNotEmpty;
                final hasLine = lineId != null && lineId.isNotEmpty;

                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'HUBUNGI PENYEDIA',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: const Color(0xFF059669),
                              shape: BoxShape.circle,
                              image: photoUrl != null
                                  ? DecorationImage(
                                      image: NetworkImage(photoUrl),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            child: photoUrl == null
                                ? Center(
                                    child: Text(
                                      namaPenyedia.isNotEmpty
                                          ? namaPenyedia[0].toUpperCase()
                                          : 'P',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              namaPenyedia,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A2E1D),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Menampilkan kontak secara dinamis berdasarkan data yang diisi
                      if (hasWA || hasTG || hasLine)
                        Row(
                          children: [
                            if (hasWA)
                              Expanded(
                                child: _buildContactBtn(
                                  'WhatsApp',
                                  const Color(0xFF25D366),
                                  () => _bukaKontak('WA', noHp),
                                ),
                              ),
                            if (hasWA && (hasTG || hasLine))
                              const SizedBox(width: 8),
                            if (hasTG)
                              Expanded(
                                child: _buildContactBtn(
                                  'Telegram',
                                  const Color(0xFF229ED9),
                                  () => _bukaKontak('TG', tgId),
                                ),
                              ),
                            if ((hasWA || hasTG) && hasLine)
                              const SizedBox(width: 8),
                            if (hasLine)
                              Expanded(
                                child: _buildContactBtn(
                                  'LINE',
                                  const Color(0xFF00B900),
                                  () => _bukaKontak('LINE', lineId),
                                ),
                              ),
                          ],
                        )
                      else
                        const Text(
                          'Penyedia belum melengkapi info kontak.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B7280),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      );
    });
  }

  // --- Desain Item: Riwayat (Ditolak / Selesai / Dibatalkan) ---
  Widget _buildHistoryItem(QueryDocumentSnapshot klaimDoc) {
    final statusKlaim = klaimDoc['status'];
    final isSuccess = statusKlaim == 'Selesai';
    final isCanceled = statusKlaim == 'Dibatalkan';

    return _buildItemWithPostingan(
      klaimDoc,
      isClickable:
          false, // PERUBAHAN: Matikan fungsi klik untuk semua item riwayat
      (postinganData) {
        final Color statusColor = isSuccess
            ? const Color(0xFF15803D)
            : (isCanceled ? const Color(0xFF4B5563) : const Color(0xFFDC2626));
        final Color bgColor = isSuccess
            ? const Color(0xFFDCFCE7)
            : (isCanceled ? const Color(0xFFE5E7EB) : const Color(0xFFFEE2E2));
        final IconData statusIcon = isSuccess
            ? Icons.check_box
            : (isCanceled ? Icons.cancel_presentation : Icons.cancel);

        final kategori = _getKategoriUtama(postinganData);
        final berat = postinganData['berat_kg']?.toString() ?? '0';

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
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: Icon(statusIcon, color: statusColor)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kategori,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A2E1D),
                      ),
                    ),
                    Text(
                      '$berat kg',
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
                  color: bgColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusKlaim,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContactBtn(String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
