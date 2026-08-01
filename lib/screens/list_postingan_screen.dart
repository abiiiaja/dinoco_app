import 'package:flutter/material.dart';
import 'detail_post_penampung_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:string_similarity/string_similarity.dart';
import '../services/postingan_service.dart';
import '../services/location_service.dart'; // Sesuaikan jika nama file Anda lokasi_service.dart
import '../utils/format_util.dart';

class ListPostinganScreen extends StatefulWidget {
  const ListPostinganScreen({super.key});

  @override
  State<ListPostinganScreen> createState() => _ListPostinganScreenState();
}

class _ListPostinganScreenState extends State<ListPostinganScreen> {
  final List<String> _kategoriBaku = [
    'Sisa Nasi & Roti',
    'Sisa Sayur',
    'Kulit & Ampas Buah',
    'Ampas Kelapa',
    'Ampas Tahu/Kedelai',
    'Ampas Kopi/Teh',
    'Sisa Ikan/Daging',
    'Cangkang Telur',
    'Minyak Jelantah',
    'Sisa Buah Busuk',
    'Daun & Ranting',
    'Sekam/Dedak Padi',
    'Kotoran Hewan Ternak',
    'Lainnya',
  ];

  final Set<String> _kategoriTerpilih = {};

  // BARU: controller untuk search box khusus kategori "Lainnya"
  final TextEditingController _searchLainnyaController =
      TextEditingController();
  String _kataKunciLainnya = '';

  @override
  void dispose() {
    _searchLainnyaController.dispose();
    super.dispose();
  }

  // BARU: cocokkan kata kunci ke kategori_lainnya pakai string_similarity
  bool _cocokDenganPencarianLainnya(
    Map<String, dynamic> data,
    String kataKunci,
  ) {
    if (kataKunci.trim().isEmpty) {
      return true; // belum ketik apa-apa, tampilkan semua
    }

    final List<dynamic> rawKategori = data['kategori_sampah'] ?? [];
    for (final item in rawKategori) {
      if (item is Map<String, dynamic> &&
          item['kategori_baku'] == 'Lainnya' &&
          (item['kategori_lainnya'] as String?)?.isNotEmpty == true) {
        final teksLainnya = (item['kategori_lainnya'] as String).toLowerCase();
        final skor = StringSimilarity.compareTwoStrings(
          kataKunci.toLowerCase(),
          teksLainnya,
        );
        if (skor > 0.3) return true; // ambang batas kemiripan
      }
    }
    return false;
  }

  // FUNGSI BARU: Mengambil seluruh alamat, menghitung jarak, lalu menyortirnya
  // FUNGSI BARU: Mengambil alamat SPESIFIK tiap postingan, menghitung jarak, lalu menyortirnya
  Future<List<Map<String, dynamic>>> _prosesDanSortJarak(
    List<QueryDocumentSnapshot> docs,
    double latPenampung,
    double lonPenampung,
  ) async {
    // 1. Eksekusi pencarian jarak secara paralel untuk semua postingan
    final futures = docs.map((doc) async {
      final data = doc.data() as Map<String, dynamic>;
      final uidPenyedia = data['uid_penyedia'] ?? '';

      // Ambil ID Alamat yang spesifik dipilih penyedia saat membuat postingan
      final idAlamat = data['id_alamat'] ?? '';

      double jarakKm = 999999.0; // Nilai default sangat besar jika gagal
      String teksJarak = '- km';

      Map<String, dynamic>? alamatPostingan;

      // 2. Gunakan ambilAlamatById jika id_alamat tersedia
      if (idAlamat.isNotEmpty) {
        alamatPostingan = await PostinganService().ambilAlamatById(
          uidPenyedia,
          idAlamat,
        );
      }

      // 3. Fallback (cadangan) untuk data lama yang belum punya id_alamat
      alamatPostingan ??= await PostinganService().ambilAlamatUtama(
        uidPenyedia,
      );

      if (alamatPostingan != null) {
        final lat = alamatPostingan['latitude'] as double?;
        final lon = alamatPostingan['longitude'] as double?;

        if (lat != null && lon != null) {
          jarakKm = LokasiService().hitungJarak(
            latPenampung,
            lonPenampung,
            lat,
            lon,
          );
          teksJarak = LokasiService().formatJarak(jarakKm);
        }
      }

      return {
        'doc': doc,
        'data': data,
        'jarak_km': jarakKm,
        'teks_jarak': teksJarak,
      };
    });

    final hasilList = await Future.wait(futures);

    // 4. Sortir seluruh daftar murni dari jarak_km terkecil ke terbesar
    hasilList.sort(
      (a, b) => (a['jarak_km'] as double).compareTo(b['jarak_km'] as double),
    );

    return hasilList;
  }

  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.7,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filter Kategori',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A2E1D),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setModalState(() => _kategoriTerpilih.clear());
                          setState(() {});
                        },
                        child: const Text(
                          'Reset',
                          style: TextStyle(color: Color(0xFFE11D48)),
                        ),
                      ),
                    ],
                  ),
                  const Divider(),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      'Pilih jenis sampah (bisa lebih dari satu):',
                      style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _kategoriBaku.length,
                      itemBuilder: (context, index) {
                        final kategori = _kategoriBaku[index];
                        final isSelected = _kategoriTerpilih.contains(kategori);

                        return CheckboxListTile(
                          title: Text(
                            kategori,
                            style: const TextStyle(fontSize: 14),
                          ),
                          value: isSelected,
                          activeColor: const Color(0xFF16A34A),
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          onChanged: (bool? value) {
                            setModalState(() {
                              if (value == true) {
                                _kategoriTerpilih.add(kategori);
                              } else {
                                _kategoriTerpilih.remove(kategori);
                              }
                            });
                            setState(() {});
                          },
                        );
                      },
                    ),
                  ),
                  // BARU: search box khusus, cuma muncul kalau "Lainnya" dicentang
                  if (_kategoriTerpilih.contains('Lainnya'))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextField(
                        controller: _searchLainnyaController,
                        decoration: InputDecoration(
                          hintText: 'Cari jenis spesifik (misal: empon-empon)',
                          hintStyle: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF9CA3AF),
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            size: 20,
                            color: Color(0xFF9CA3AF),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF9FAFB),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFE5E7EB),
                            ),
                          ),
                        ),
                        onChanged: (value) {
                          // Update state PARENT (bukan modal) supaya list utama ikut ter-filter
                          setState(() => _kataKunciLainnya = value);
                        },
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Terapkan Filter',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        title: const Text(
          'Cari Sampah',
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
          preferredSize: const Size.fromHeight(60),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: TextField(
                      controller:
                          _searchLainnyaController, // SAMBUNGKAN CONTROLLER
                      onChanged: (value) {
                        // OTOMATIS CENTANG 'Lainnya' JIKA MULAI MENGETIK
                        setState(() {
                          _kataKunciLainnya = value;
                          if (value.trim().isNotEmpty) {
                            _kategoriTerpilih.add('Lainnya');
                          }
                        });
                      },
                      decoration: InputDecoration(
                        icon: const Icon(
                          Icons.search,
                          color: Color(0xFF9CA3AF),
                          size: 20,
                        ),
                        hintText: 'Cari kategori lainnya (misal: tulang)...',
                        hintStyle: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 13,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: _showFilterModal,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: _kategoriTerpilih.isNotEmpty
                          ? const Color(0xFFDCFCE7)
                          : const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _kategoriTerpilih.isNotEmpty
                            ? const Color(0xFF16A34A)
                            : const Color(0xFFE5E7EB),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.filter_alt_outlined,
                          color: _kategoriTerpilih.isNotEmpty
                              ? const Color(0xFF15803D)
                              : const Color(0xFF6B7280),
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _kategoriTerpilih.isNotEmpty
                              ? 'Filter (${_kategoriTerpilih.length})'
                              : 'Filter',
                          style: TextStyle(
                            color: _kategoriTerpilih.isNotEmpty
                                ? const Color(0xFF15803D)
                                : const Color(0xFF6B7280),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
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
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FutureBuilder<Map<String, dynamic>?>(
              future: PostinganService().ambilAlamatUtama(
                FirebaseAuth.instance.currentUser!.uid,
              ),
              builder: (context, alamatSnapshot) {
                if (alamatSnapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF16A34A),
                      ),
                    ),
                  );
                }

                final alamatPenampung = alamatSnapshot.data;
                final latPenampung = alamatPenampung?['latitude'] as double?;
                final lonPenampung = alamatPenampung?['longitude'] as double?;

                return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('postingan')
                      .where('status', isEqualTo: 'Tersedia')
                      .snapshots(),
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
                          child: Text('Gagal memuat: ${snapshot.error}'),
                        ),
                      );
                    }

                    var docs = snapshot.data?.docs ?? [];

                    // Pengecekan filter kategori
                    if (_kategoriTerpilih.isNotEmpty) {
                      docs = docs.where((doc) {
                        final data = doc.data();

                        final List<dynamic> rawKategoriBaru =
                            data['kategori_sampah'] ?? [];
                        final List<String> kategoriBakuList = rawKategoriBaru
                            .whereType<Map<String, dynamic>>()
                            .map((k) => k['kategori_baku'] as String? ?? '')
                            .toList();

                        final List<String> kategoriLamaList = List<String>.from(
                          data['kategori'] ?? [],
                        );

                        final List<String> semuaKategori = [
                          ...kategoriBakuList,
                          ...kategoriLamaList,
                        ];

                        // 1. Cek kecocokan dengan kategori baku (selain 'Lainnya')
                        final bool adaKategoriBakuCocok = semuaKategori.any(
                          (k) =>
                              k != 'Lainnya' && _kategoriTerpilih.contains(k),
                        );

                        // 2. Cek khusus untuk kategori 'Lainnya' dan pencariannya
                        bool adaLainnyaCocok = false;
                        if (_kategoriTerpilih.contains('Lainnya')) {
                          if (_kataKunciLainnya.trim().isEmpty) {
                            // Jika tidak ketik apa-apa, tampilkan asal ada label 'Lainnya'
                            adaLainnyaCocok = semuaKategori.contains('Lainnya');
                          } else {
                            // Jika mengetik, gunakan algoritma string similarity
                            adaLainnyaCocok = _cocokDenganPencarianLainnya(
                              data,
                              _kataKunciLainnya,
                            );
                          }
                        }

                        // LOGIKA OR KEMBALI SEHAT: Tampilkan jika salah satu syarat terpenuhi
                        return adaKategoriBakuCocok || adaLainnyaCocok;
                      }).toList();
                    }

                    if (docs.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Text('Belum ada postingan yang sesuai'),
                        ),
                      );
                    }

                    // Pastikan kita punya titik acuan jarak sebelum memanggil fungsi sortir
                    if (latPenampung != null && lonPenampung != null) {
                      return FutureBuilder<List<Map<String, dynamic>>>(
                        future: _prosesDanSortJarak(
                          docs,
                          latPenampung,
                          lonPenampung,
                        ),
                        builder: (context, sortedSnapshot) {
                          if (sortedSnapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 40),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: Color(0xFF16A34A),
                                ),
                              ),
                            );
                          }

                          final sortedList = sortedSnapshot.data ?? [];

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Diurutkan berdasarkan jarak terdekat · ${sortedList.length} postingan tersedia',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                              const SizedBox(height: 12),
                              ...sortedList.map((item) {
                                final data =
                                    item['data'] as Map<String, dynamic>;
                                final String teksJarak =
                                    item['teks_jarak'] as String;

                                // Ekstrak kategori (Support Data Lama & Baru)
                                final List<dynamic> rawKategoriBaru =
                                    data['kategori_sampah'] ?? [];
                                final List<String> rawKategoriLama =
                                    List<String>.from(data['kategori'] ?? []);

                                final List<String> kategoriDisplay = [];

                                if (rawKategoriBaru.isNotEmpty) {
                                  for (var itemCat in rawKategoriBaru) {
                                    if (itemCat is Map<String, dynamic>) {
                                      final baku =
                                          itemCat['kategori_baku'] as String? ??
                                          '';
                                      final lainnya =
                                          itemCat['kategori_lainnya']
                                              as String? ??
                                          '';

                                      if (baku == 'Lainnya' &&
                                          lainnya.isNotEmpty) {
                                        kategoriDisplay.add(lainnya);
                                      } else if (baku.isNotEmpty &&
                                          baku != 'Lainnya') {
                                        kategoriDisplay.add(baku);
                                      }
                                    }
                                  }
                                } else if (rawKategoriLama.isNotEmpty) {
                                  kategoriDisplay.addAll(rawKategoriLama);
                                }

                                final waktuPosting =
                                    (data['waktu_dibuat'] as Timestamp?)
                                        ?.toDate();
                                final teksWaktu = waktuPosting != null
                                    ? FormatUtil.waktuLalu(waktuPosting)
                                    : 'Baru saja';

                                final List<dynamic> fotoUrls =
                                    data['foto_urls'] ?? [];
                                final String? fotoUtama = fotoUrls.isNotEmpty
                                    ? fotoUrls.first.toString()
                                    : null;

                                // EKSTRAK ID DOKUMEN DARI ITEM
                                final doc =
                                    item['doc'] as QueryDocumentSnapshot;

                                return _buildListItem(
                                  context,
                                  kategoriDisplay,
                                  '${data['berat_kg']} kg',
                                  teksJarak,
                                  teksWaktu,
                                  fotoUtama,
                                  doc.id, // Tiket 1: ID Postingan
                                  data,
                                );
                              }),
                            ],
                          );
                        },
                      );
                    } else {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Text(
                            'Gagal mendapatkan lokasi penampung untuk menghitung jarak.',
                          ),
                        ),
                      );
                    }
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListItem(
    BuildContext context,
    List<String> categories,
    String weight,
    String distance,
    String time,
    String? imageUrl,
    String postinganId, // Parameter baru yang kita tambahkan
    Map<String, dynamic> postinganData, // Parameter baru yang kita tambahkan
  ) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DetailPostPenampungScreen(
            postinganId: postinganId,
            postinganData: postinganData,
            jarakString: distance, // Memakai parameter distance yang sudah ada
          ),
        ),
      ),
      borderRadius: BorderRadius.circular(14),
      child: Container(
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
              width: 70,
              height: 70,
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
                      child: Text('🌿', style: TextStyle(fontSize: 28)),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: categories
                        .map(
                          (c) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              c,
                              style: const TextStyle(
                                color: Color(0xFF15803D),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  // KODE BARU (SOLUSI ANTI-OVERFLOW)
                  Wrap(
                    spacing:
                        12, // Jarak horizontal antar kotak (Berat, Jarak, Waktu)
                    runSpacing:
                        8, // Jarak vertikal jika elemen terpaksa turun ke baris baru
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      // --- Indikator Berat ---
                      Row(
                        mainAxisSize: MainAxisSize
                            .min, // Kunci agar Row hanya selebar isinya
                        children: [
                          const Icon(
                            Icons.scale,
                            size: 12,
                            color: Color(0xFFD97706),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            weight,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A2E1D),
                            ),
                          ),
                        ],
                      ),

                      // --- Indikator Jarak ---
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 12,
                            color: Color(0xFFE11D48),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            distance,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A2E1D),
                            ),
                          ),
                        ],
                      ),

                      // --- Indikator Waktu ---
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 12,
                            color: Color(0xFF6B7280),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            time,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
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
