import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/format_util.dart';

class DetailPostPenampungScreen extends StatefulWidget {
  final String postinganId;
  final Map<String, dynamic> postinganData;
  final String jarakString;

  const DetailPostPenampungScreen({
    super.key,
    required this.postinganId,
    required this.postinganData,
    required this.jarakString,
  });

  @override
  State<DetailPostPenampungScreen> createState() =>
      _DetailPostPenampungScreenState();
}

class _DetailPostPenampungScreenState extends State<DetailPostPenampungScreen> {
  bool _isClaimed = false;
  String? _statusKlaim; // Variabel baru untuk menyimpan status spesifik klaim
  bool _isLoading = false;
  bool _isMapLoading = false;
  int _currentImageIndex = 0;

  final String? _currentUid = FirebaseAuth.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _cekStatusKlaim();
  }

  Future<void> _cekStatusKlaim() async {
    if (_currentUid == null || isOwnPost) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('klaim')
          .where('id_postingan', isEqualTo: widget.postinganId)
          .where('id_penampung', isEqualTo: _currentUid)
          .get();

      if (snapshot.docs.isNotEmpty) {
        // Cari klaim yang statusnya Menunggu, Disetujui, atau Selesai
        String? statusDitemukan;
        for (var doc in snapshot.docs) {
          final st = doc['status'];
          if (st == 'Disetujui' || st == 'Menunggu' || st == 'Selesai') {
            statusDitemukan = st;
            // Prioritaskan 'Disetujui' jika kebetulan ada beberapa riwayat klaim
            if (st == 'Disetujui') break;
          }
        }

        if (statusDitemukan != null) {
          setState(() {
            _isClaimed = true;
            _statusKlaim = statusDitemukan;
          });
        }
      }
    } catch (e) {
      debugPrint("Gagal mengecek klaim: $e");
    }
  }

  bool get isOwnPost {
    return _currentUid != null &&
        _currentUid == widget.postinganData['uid_penyedia'];
  }

  List<String> _getKategoriList() {
    final List<dynamic> rawKategori =
        widget.postinganData['kategori_sampah'] ?? [];
    final List<String> kategoriDisplay = [];

    for (var item in rawKategori) {
      if (item is Map<String, dynamic>) {
        final baku = item['kategori_baku'] as String? ?? '';
        final lainnya = item['kategori_lainnya'] as String? ?? '';
        if (baku == 'Lainnya' && lainnya.isNotEmpty) {
          kategoriDisplay.add(lainnya);
        } else if (baku.isNotEmpty && baku != 'Lainnya') {
          kategoriDisplay.add(baku);
        }
      } else if (item is String) {
        kategoriDisplay.add(item);
      }
    }
    return kategoriDisplay.isEmpty ? ['Tanpa Kategori'] : kategoriDisplay;
  }

  Future<void> _ajukanKlaim() async {
    if (_currentUid == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await FirebaseFirestore.instance.collection('klaim').add({
        'id_postingan': widget.postinganId,
        'id_penampung': _currentUid,
        'status': 'Menunggu',
        'waktu_klaim': FieldValue.serverTimestamp(),
      });

      setState(() {
        _isClaimed = true;
        _statusKlaim = 'Menunggu';
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Klaim berhasil diajukan! Menunggu persetujuan penyedia.',
            ),
            backgroundColor: Color(0xFF16A34A),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengajukan klaim: $e'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    }
  }

  Future<void> _bukaGoogleMaps() async {
    setState(() => _isMapLoading = true);
    try {
      final uidPenyedia = widget.postinganData['uid_penyedia'];
      final idAlamat = widget.postinganData['id_alamat'];

      if (uidPenyedia == null) throw 'UID Penyedia tidak ditemukan';

      DocumentSnapshot? alamatDoc;

      if (idAlamat != null && idAlamat.toString().isNotEmpty) {
        alamatDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(uidPenyedia)
            .collection('alamat')
            .doc(idAlamat)
            .get();
      }

      if (alamatDoc == null || !alamatDoc.exists) {
        final query = await FirebaseFirestore.instance
            .collection('users')
            .doc(uidPenyedia)
            .collection('alamat')
            .where('is_alamat_utama', isEqualTo: true)
            .limit(1)
            .get();

        if (query.docs.isNotEmpty) {
          alamatDoc = query.docs.first;
        }
      }

      if (alamatDoc != null && alamatDoc.exists) {
        final data = alamatDoc.data() as Map<String, dynamic>;
        final lat = data['latitude'];
        final lon = data['longitude'];

        if (lat != null && lon != null) {
          final url = Uri.parse(
            'https://www.google.com/maps/search/?api=1&query=$lat,$lon',
          );
          if (await canLaunchUrl(url)) {
            await launchUrl(url, mode: LaunchMode.externalApplication);
          } else {
            throw 'Tidak dapat membuka Google Maps';
          }
        } else {
          throw 'Koordinat tidak ditemukan pada alamat ini';
        }
      } else {
        throw 'Data lokasi tidak ditemukan atau telah dihapus';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuka peta: $e'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isMapLoading = false);
      }
    }
  }

  void _lihatFotoPenuh(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(10),
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              panEnabled: true,
              minScale: 0.5,
              maxScale: 4,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(imageUrl, fit: BoxFit.contain),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: InkWell(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final berat = widget.postinganData['berat_kg']?.toString() ?? '0';
    final deskripsi =
        widget.postinganData['deskripsi']?.toString() ?? 'Tidak ada deskripsi.';

    final Timestamp? waktuTimestamp =
        widget.postinganData['waktu_dibuat'] ??
        widget.postinganData['waktu_posting'];
    final String waktuLalu = waktuTimestamp != null
        ? FormatUtil.waktuLalu(waktuTimestamp.toDate())
        : 'Baru saja';

    final List<dynamic> fotoUrls =
        widget.postinganData['foto_urls'] ??
        widget.postinganData['foto_sampah'] ??
        [];

    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      body: Column(
        children: [
          // --- Area Gambar Header ---
          Stack(
            children: [
              Container(
                height: 350,
                width: double.infinity,
                color: const Color(0xFFDCFCE7),
                child: fotoUrls.isNotEmpty
                    ? PageView.builder(
                        itemCount: fotoUrls.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentImageIndex = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () =>
                                _lihatFotoPenuh(fotoUrls[index].toString()),
                            child: Image.network(
                              fotoUrls[index].toString(),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Center(
                                    child: Icon(
                                      Icons.broken_image,
                                      size: 50,
                                      color: Color(0xFF9CA3AF),
                                    ),
                                  ),
                            ),
                          );
                        },
                      )
                    : const Center(
                        child: Text('🌿', style: TextStyle(fontSize: 80)),
                      ),
              ),
              Positioned(
                top: 40,
                left: 16,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      size: 18,
                      color: Color(0xFF1A2E1D),
                    ),
                  ),
                ),
              ),
              if (fotoUrls.length > 1)
                Positioned(
                  bottom: 12,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      fotoUrls.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentImageIndex == index ? 20 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: _currentImageIndex == index
                              ? const Color(0xFF16A34A)
                              : Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),

          // --- Detail ---
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _getKategoriList()
                        .map((k) => _buildTag(k))
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoCard('⚖️', '$berat kg', 'Berat'),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildInfoCard(
                          '📍',
                          widget.jarakString,
                          'Jarak',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: _buildInfoCard('🕐', waktuLalu, 'Waktu')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'DESKRIPSI',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          deskripsi,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: Color(0xFF1A2E1D),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isMapLoading ? null : _bukaGoogleMaps,
                      icon: _isMapLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Color(0xFF16A34A),
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.map_outlined,
                              color: Color(0xFF16A34A),
                            ),
                      label: Text(
                        _isMapLoading
                            ? 'Memuat Lokasi...'
                            : 'Lihat Lokasi di Google Maps',
                        style: const TextStyle(
                          color: Color(0xFF16A34A),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(
                            color: Color(0xFF16A34A),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // --- Bottom Action ---
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
            ),
            child: _buildBottomAction(),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomAction() {
    if (isOwnPost) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: const Text(
          '🌿 Ini adalah postingan Anda',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF4B5563),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    if (_isClaimed && _statusKlaim != null) {
      String pesanStatus = '';
      if (_statusKlaim == 'Menunggu') {
        pesanStatus = '✓ Klaim Diajukan — Menunggu Persetujuan';
      } else if (_statusKlaim == 'Disetujui') {
        pesanStatus = '✓ Sudah Disetujui';
      } else if (_statusKlaim == 'Selesai') {
        pesanStatus = '✓ Transaksi Selesai';
      }

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFDCFCE7),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          pesanStatus,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF15803D),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    return ElevatedButton(
      onPressed: _isLoading ? null : _ajukanKlaim,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF16A34A),
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 0,
      ),
      child: _isLoading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2.5,
              ),
            )
          : const Text(
              'Ajukan Klaim',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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

  Widget _buildInfoCard(String icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A2E1D),
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }
}
