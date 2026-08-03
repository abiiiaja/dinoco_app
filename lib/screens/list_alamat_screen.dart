import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'buat_alamat_tambahan_screen.dart';

class ListAlamatScreen extends StatelessWidget {
  const ListAlamatScreen({super.key});

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _alamatRef => FirebaseFirestore
      .instance
      .collection('users')
      .doc(_uid)
      .collection('alamat');

  // ============ LOGIC: UPDATE is_alamat_utama ============
  Future<void> _jadikanUtama(
    BuildContext context,
    String idAlamatTerpilih,
  ) async {
    try {
      final semuaAlamat = await _alamatRef.get();
      final batch = FirebaseFirestore.instance.batch();

      for (final doc in semuaAlamat.docs) {
        batch.update(doc.reference, {
          'is_alamat_utama': doc.id == idAlamatTerpilih,
        });
      }

      await batch.commit();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengubah alamat utama: $e')),
        );
      }
    }
  }

  // ============ LOGIC: DELETE alamat ============
  Future<void> _hapusAlamat(
    BuildContext context,
    String idAlamat,
    bool isUtama,
  ) async {
    final semuaAlamat = await _alamatRef.get();

    if (semuaAlamat.docs.length <= 1) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak bisa hapus — minimal harus ada 1 alamat'),
          ),
        );
      }
      return;
    }

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Alamat?'),
        content: const Text('Alamat ini akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (konfirmasi != true) return;

    try {
      await _alamatRef.doc(idAlamat).delete();

      if (isUtama) {
        final sisaAlamat = semuaAlamat.docs
            .where((d) => d.id != idAlamat)
            .toList();
        if (sisaAlamat.isNotEmpty) {
          await _alamatRef.doc(sisaAlamat.first.id).update({
            'is_alamat_utama': true,
          });
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menghapus alamat: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Membungkus Scaffold dengan PopScope untuk mengendalikan tombol Back fisik pada perangkat (khususnya Android)
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        // Membersihkan seluruh tumpukan halaman dan kembali ke root (Bottom Nav / Profil)
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF0FDF4),
        appBar: AppBar(
          // Memodifikasi tombol Back di layar AppBar
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF1A2E1D)),
            onPressed: () {
              // Membersihkan seluruh tumpukan halaman dan kembali ke root (Bottom Nav / Profil)
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
          title: const Text(
            'Daftar Alamat',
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
              const Row(
                children: [
                  Icon(Icons.lock_outline, size: 14, color: Color(0xFFD97706)),
                  SizedBox(width: 6),
                  Text(
                    'Nama alamat hanya terlihat oleh kamu.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ============ LOGIC: READ (real-time) ============
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _alamatRef.snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF16A34A),
                        ),
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text('Gagal memuat alamat: ${snapshot.error}'),
                      ),
                    );
                  }

                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: Text('Belum ada alamat tersimpan')),
                    );
                  }

                  final sortedDocs = [...docs]
                    ..sort((a, b) {
                      final aUtama =
                          (a.data()['is_alamat_utama'] as bool?) ?? false;
                      final bUtama =
                          (b.data()['is_alamat_utama'] as bool?) ?? false;
                      return aUtama == bUtama ? 0 : (aUtama ? -1 : 1);
                    });

                  return Column(
                    children: sortedDocs.map((doc) {
                      final data = doc.data();
                      final namaAlamat =
                          data['nama_alamat'] as String? ?? 'Tanpa Nama';
                      final isUtama =
                          (data['is_alamat_utama'] as bool?) ?? false;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _AlamatCard(
                          namaAlamat: namaAlamat,
                          isUtama: isUtama,
                          onJadikanUtama: () => _jadikanUtama(context, doc.id),
                          onHapus: () => _hapusAlamat(context, doc.id, isUtama),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),

              const SizedBox(height: 4),

              // --- Tombol Tambah Alamat ---
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BuatAlamatTambahanScreen(),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF16A34A),
                      width: 1.5,
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, color: Color(0xFF16A34A), size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Tambah Alamat Baru',
                        style: TextStyle(
                          color: Color(0xFF16A34A),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlamatCard extends StatelessWidget {
  final String namaAlamat;
  final bool isUtama;
  final VoidCallback onJadikanUtama;
  final VoidCallback onHapus;

  const _AlamatCard({
    required this.namaAlamat,
    required this.isUtama,
    required this.onJadikanUtama,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isUtama ? const Color(0xFF16A34A) : const Color(0xFFE5E7EB),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isUtama
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.location_on,
                  color: isUtama
                      ? const Color(0xFF16A34A)
                      : const Color(0xFF9CA3AF),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          namaAlamat,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A2E1D),
                          ),
                        ),
                        if (isUtama) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Dipilih',
                              style: TextStyle(
                                color: Color(0xFF15803D),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Koordinat tersimpan',
                      style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                    ),
                  ],
                ),
              ),
              if (!isUtama)
                InkWell(
                  onTap: onHapus,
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
          if (!isUtama) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onJadikanUtama,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDCFCE7),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Jadikan Alamat Dipilih',
                  style: TextStyle(
                    color: Color(0xFF15803D),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
