import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/format_util.dart';
import 'edit_postingan_screen.dart';

class DetailPostPenyediaScreen extends StatefulWidget {
  final String postinganId;
  final Map<String, dynamic> postinganData;

  const DetailPostPenyediaScreen({
    super.key,
    required this.postinganId,
    required this.postinganData,
  });

  @override
  State<DetailPostPenyediaScreen> createState() =>
      _DetailPostPenyediaScreenState();
}

class _DetailPostPenyediaScreenState extends State<DetailPostPenyediaScreen> {
  bool _isProcessing = false;

  List<String> _getKategoriList(Map<String, dynamic> data) {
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
    return kategoriDisplay.isNotEmpty ? kategoriDisplay : ['Tanpa Kategori'];
  }

  Future<void> _setujuiKlaim(String idKlaimTerpilih) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Setujui Klaim?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Klaim dari penampung lain akan otomatis ditolak dan status postingan menjadi "Diklaim".',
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
              'Ya, Setujui',
              style: TextStyle(
                color: Color(0xFF16A34A),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isProcessing = true);

    try {
      final batch = FirebaseFirestore.instance.batch();

      // 1. Setujui klaim terpilih
      final klaimTerpilihRef = FirebaseFirestore.instance
          .collection('klaim')
          .doc(idKlaimTerpilih);
      batch.update(klaimTerpilihRef, {'status': 'Disetujui'});

      // 2. Tolak klaim lain
      final klaimLainSnap = await FirebaseFirestore.instance
          .collection('klaim')
          .where('id_postingan', isEqualTo: widget.postinganId)
          .where('status', isEqualTo: 'Menunggu')
          .get();

      for (var doc in klaimLainSnap.docs) {
        if (doc.id != idKlaimTerpilih) {
          batch.update(doc.reference, {'status': 'Ditolak'});
        }
      }

      // 3. Update status postingan ke 'Diklaim'
      final postRef = FirebaseFirestore.instance
          .collection('postingan')
          .doc(widget.postinganId);
      batch.update(postRef, {'status': 'Diklaim'});

      await batch.commit();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Klaim berhasil disetujui!'),
            backgroundColor: Color(0xFF16A34A),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyetujui klaim: $e'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
        setState(() => _isProcessing = false);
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

  // LOGIKA DIPERBARUI: Penolakan Klaim Atomik + Navigasi Edit
  Future<void> _peringatanEditPostingan(int totalKlaimMenunggu) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Peringatan Edit',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFFDC2626),
          ),
        ),
        content: Text(
          'Saat ini ada $totalKlaimMenunggu penampung yang menunggu persetujuan Anda.\n\nJika Anda melanjutkan edit, status postingan akan "Disembunyikan" dan SEMUA klaim yang ada saat ini akan OTOMATIS DITOLAK karena spesifikasi sampah mungkin berubah.',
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
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Lanjut Edit',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      setState(() => _isProcessing = true);

      try {
        final batch = FirebaseFirestore.instance.batch();

        // 1. Ubah status postingan menjadi Disembunyikan
        final postRef = FirebaseFirestore.instance
            .collection('postingan')
            .doc(widget.postinganId);
        batch.update(postRef, {'status': 'Disembunyikan'});

        // 2. Tarik semua klaim yang menunggu pada postingan ini, lalu tolak semuanya
        final klaimSnap = await FirebaseFirestore.instance
            .collection('klaim')
            .where('id_postingan', isEqualTo: widget.postinganId)
            .where('status', isEqualTo: 'Menunggu')
            .get();

        for (var doc in klaimSnap.docs) {
          batch.update(doc.reference, {'status': 'Ditolak'});
        }

        // Eksekusi semua perubahan sekaligus (Atomik)
        await batch.commit();

        if (mounted) {
          setState(() => _isProcessing = false);

          // Tutup halaman detail dan arahkan langsung ke halaman form Edit Postingan
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EditPostinganScreen(
                postinganId: widget.postinganId,
                postinganData: widget.postinganData,
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isProcessing = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Terjadi kesalahan sistem: $e'),
              backgroundColor: const Color(0xFFDC2626),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.postinganData;
    final kategoriList = _getKategoriList(data);
    final berat = data['berat_kg']?.toString() ?? '0';
    final waktuPosting =
        (data['waktu_dibuat'] ?? data['waktu_posting'] as Timestamp?)?.toDate();
    final waktuLalu = waktuPosting != null
        ? FormatUtil.waktuLalu(waktuPosting)
        : 'Baru saja';

    final List<dynamic> fotoUrls =
        data['foto_urls'] ?? data['foto_sampah'] ?? [];
    final imageUrl = fotoUrls.isNotEmpty ? fotoUrls.first.toString() : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        title: const Text(
          'Detail Postingan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A2E1D),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Color(0xFF1A2E1D)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE5E7EB), height: 1),
        ),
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
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(10),
                      image: imageUrl != null
                          ? DecorationImage(
                              image: NetworkImage(imageUrl),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: imageUrl == null
                        ? const Center(
                            child: Text('🌿', style: TextStyle(fontSize: 48)),
                          )
                        : null,
                  ),
                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: kategoriList.map((k) => _buildTag(k)).toList(),
                  ),

                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.scale,
                            size: 14,
                            color: Color(0xFFD97706),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$berat kg',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A2E1D),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 14,
                            color: Color(0xFF6B7280),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            waktuLalu,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A2E1D),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // --- Daftar Klaim Masuk ---
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('klaim')
                  .where('id_postingan', isEqualTo: widget.postinganId)
                  .where('status', isEqualTo: 'Menunggu')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF16A34A)),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        'Terjadi kesalahan: ${snapshot.error}',
                        style: const TextStyle(color: Color(0xFFDC2626)),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final klaimDocs = snapshot.data?.docs.toList() ?? [];
                final jumlahKlaim = klaimDocs.length;

                klaimDocs.sort((a, b) {
                  final dataA = a.data() as Map<String, dynamic>;
                  final dataB = b.data() as Map<String, dynamic>;
                  final waktuA = dataA['waktu_klaim'] as Timestamp?;
                  final waktuB = dataB['waktu_klaim'] as Timestamp?;
                  if (waktuA == null || waktuB == null) return 0;
                  return waktuB.compareTo(waktuA);
                });

                return Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Klaim Masuk',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A2E1D),
                          ),
                        ),
                        // TOMBOL EDIT BERADA DI SINI, TEPAT DI SEBELAH JUMLAH KLAIM
                        Row(
                          children: [
                            if (jumlahKlaim > 0)
                              InkWell(
                                onTap: _isProcessing
                                    ? null
                                    : () =>
                                          _peringatanEditPostingan(jumlahKlaim),
                                child: Container(
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEE2E2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: _isProcessing
                                      ? const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            color: Color(0xFFDC2626),
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.edit,
                                          size: 14,
                                          color: Color(0xFFDC2626),
                                        ),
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
                              child: Text(
                                '$jumlahKlaim penampung',
                                style: const TextStyle(
                                  color: Color(0xFFD97706),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (klaimDocs.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 20),
                        child: Text(
                          'Belum ada klaim baru yang masuk.',
                          style: TextStyle(color: Color(0xFF6B7280)),
                        ),
                      ),

                    ...klaimDocs.map((klaimDoc) {
                      final klaimData = klaimDoc.data() as Map<String, dynamic>;
                      final idPenampung = klaimData['id_penampung'];
                      final waktuKlaim =
                          (klaimData['waktu_klaim'] as Timestamp?)?.toDate();
                      final waktuKlaimStr = waktuKlaim != null
                          ? FormatUtil.waktuLalu(waktuKlaim)
                          : 'Baru saja';

                      return FutureBuilder<DocumentSnapshot>(
                        future: FirebaseFirestore.instance
                            .collection('users')
                            .doc(idPenampung)
                            .get(),
                        builder: (context, userSnap) {
                          if (!userSnap.hasData) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: Color(0xFF16A34A),
                                ),
                              ),
                            );
                          }

                          final userData =
                              userSnap.data?.data() as Map<String, dynamic>? ??
                              {};
                          final name = userData['nama'] ?? 'Penampung';
                          final initials = name.isNotEmpty
                              ? name.substring(0, 2).toUpperCase()
                              : '??';

                          final noHp = userData['nomor_hp'] as String?;
                          final tgId = userData['telegram_id'] as String?;
                          final lineId = userData['line_id'] as String?;

                          final hasWA = noHp != null && noHp.isNotEmpty;
                          final hasTG = tgId != null && tgId.isNotEmpty;
                          final hasLine = lineId != null && lineId.isNotEmpty;

                          return _buildClaimCard(
                            klaimDoc.id,
                            initials,
                            name,
                            waktuKlaimStr,
                            const Color(0xFF16A34A),
                            hasWA: hasWA,
                            hasTG: hasTG,
                            hasLine: hasLine,
                            noHp: noHp,
                            tgId: tgId,
                            lineId: lineId,
                          );
                        },
                      );
                    }),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFDCFCE7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF15803D),
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildClaimCard(
    String idKlaim,
    String initials,
    String name,
    String time,
    Color avatarColor, {
    required bool hasWA,
    required bool hasTG,
    required bool hasLine,
    String? noHp,
    String? tgId,
    String? lineId,
  }) {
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
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: avatarColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A2E1D),
                      ),
                    ),
                    Text(
                      'Mengajukan klaim $time',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (hasWA || hasTG || hasLine)
            Row(
              children: [
                if (hasWA)
                  Expanded(
                    child: _buildContactBtn(
                      'WA',
                      const Color(0xFFDCFCE7),
                      const Color(0xFF15803D),
                      () => _bukaKontak('WA', noHp!),
                    ),
                  ),
                if (hasWA && (hasTG || hasLine)) const SizedBox(width: 8),
                if (hasTG)
                  Expanded(
                    child: _buildContactBtn(
                      'TG',
                      const Color(0xFFDBEAFE),
                      const Color(0xFF1D4ED8),
                      () => _bukaKontak('TG', tgId!),
                    ),
                  ),
                if ((hasWA || hasTG) && hasLine) const SizedBox(width: 8),
                if (hasLine)
                  Expanded(
                    child: _buildContactBtn(
                      'LINE',
                      const Color(0xFFDCFCE7),
                      const Color(0xFF065F46),
                      () => _bukaKontak('LINE', lineId!),
                    ),
                  ),
              ],
            ),
          if (hasWA || hasTG || hasLine) const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isProcessing ? null : () => _setujuiKlaim(idKlaim),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: _isProcessing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      '✓ Setujui Klaim Ini',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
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
