import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/imgbb_service.dart';

class EditPostinganScreen extends StatefulWidget {
  final String postinganId;
  final Map<String, dynamic> postinganData;

  const EditPostinganScreen({
    super.key,
    required this.postinganId,
    required this.postinganData,
  });

  @override
  State<EditPostinganScreen> createState() => _EditPostinganScreenState();
}

class _EditPostinganScreenState extends State<EditPostinganScreen> {
  final TextEditingController _beratController = TextEditingController();
  String _satuanPilihan = 'Kilogram';
  final Set<String> _selectedCategories = {};
  final List<TextEditingController> _lainnyaControllers = [];

  // Menggunakan List<dynamic> karena isinya bisa berupa String (URL lama) atau File (Foto baru)
  final List<dynamic> _currentImages = [null, null, null];
  final ImagePicker _picker = ImagePicker();

  bool _isSubmitting = false;
  bool _isLoadingData = true;

  String? _idAlamatUtama;
  String _namaAlamatUtama = 'Memuat lokasi...';

  final List<String> _categories = [
    'Sisa Nasi & Roti',
    'Sisa Sayur',
    'Kulit & Ampas Buah',
    'Ampas Kelapa',
    'Ampas Tahu/Kedelai',
    'Ampas Kopi/Teh',
    'Sisa Ikan/Daging',
    'Cangkang Telur',
    'Sisa Buah Busuk',
    'Daun & Ranting',
    'Sekam/Dedak Padi',
    'Kotoran Hewan Ternak',
  ];

  @override
  void initState() {
    super.initState();
    _muatDataLama();
  }

  // Menarik semua data dari dokumen sebelumnya ke dalam Form
  Future<void> _muatDataLama() async {
    final data = widget.postinganData;

    // 1. Muat Berat
    final beratLama = data['berat_kg']?.toString() ?? '';
    _beratController.text = beratLama;

    // 2. Muat Kategori
    final List<dynamic> rawCatBaru = data['kategori_sampah'] ?? [];
    final List<dynamic> rawCatLama = data['kategori'] ?? [];

    if (rawCatBaru.isNotEmpty) {
      for (var itemCat in rawCatBaru) {
        if (itemCat is Map<String, dynamic>) {
          final baku = itemCat['kategori_baku'] as String? ?? '';
          final lainnya = itemCat['kategori_lainnya'] as String? ?? '';

          if (baku == 'Lainnya' && lainnya.isNotEmpty) {
            _lainnyaControllers.add(TextEditingController(text: lainnya));
          } else if (baku.isNotEmpty && baku != 'Lainnya') {
            _selectedCategories.add(baku);
          }
        }
      }
    } else if (rawCatLama.isNotEmpty) {
      for (var cat in rawCatLama) {
        _selectedCategories.add(cat.toString());
      }
    }

    // 3. Muat Foto
    final List<dynamic> fotoUrls =
        data['foto_urls'] ?? data['foto_sampah'] ?? [];
    for (int i = 0; i < fotoUrls.length && i < 3; i++) {
      _currentImages[i] = fotoUrls[i].toString();
    }

    // 4. Muat Alamat
    _idAlamatUtama = data['id_alamat'];
    if (_idAlamatUtama != null && _idAlamatUtama!.isNotEmpty) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        try {
          final doc = await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .collection('alamat')
              .doc(_idAlamatUtama)
              .get();
          if (doc.exists) {
            _namaAlamatUtama = doc.data()?['nama_alamat'] ?? 'Alamat Tersimpan';
          } else {
            await _loadAlamatUtama();
          }
        } catch (e) {
          await _loadAlamatUtama();
        }
      }
    } else {
      await _loadAlamatUtama();
    }

    setState(() {
      _isLoadingData = false;
    });
  }

  Future<void> _loadAlamatUtama() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('alamat')
          .where('is_alamat_utama', isEqualTo: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        _idAlamatUtama = doc.id;
        _namaAlamatUtama = doc.data()['nama_alamat'] ?? 'Alamat Utama';
      } else {
        _namaAlamatUtama = 'Belum ada alamat utama';
      }
    } catch (e) {
      _namaAlamatUtama = 'Gagal memuat lokasi';
    }
  }

  @override
  void dispose() {
    _beratController.dispose();
    for (var controller in _lainnyaControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _toggleCategory(String category) {
    setState(() {
      if (_selectedCategories.contains(category)) {
        _selectedCategories.remove(category);
      } else {
        _selectedCategories.add(category);
      }
    });
  }

  void _tambahLainnya() {
    setState(() {
      _lainnyaControllers.add(TextEditingController());
    });
  }

  void _hapusLainnya(int index) {
    setState(() {
      _lainnyaControllers[index].dispose();
      _lainnyaControllers.removeAt(index);
    });
  }

  Future<void> _pickImage(ImageSource source, int index) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 70,
      );
      if (pickedFile != null) {
        setState(() {
          _currentImages[index] = File(
            pickedFile.path,
          ); // Timpa dengan foto lokal baru
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal mengambil foto: $e')));
      }
    }
  }

  void _showPickerModal(int index) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Text(
                  'Pilih Sumber Foto',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A2E1D),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library,
                  color: Color(0xFF16A34A),
                ),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.gallery, index);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_camera,
                  color: Color(0xFF16A34A),
                ),
                title: const Text('Ambil Foto Kamera'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.camera, index);
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _showGantiAlamatModal() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: FutureBuilder<QuerySnapshot>(
            future: FirebaseFirestore.instance
                .collection('users')
                .doc(uid)
                .collection('alamat')
                .get(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(40.0),
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF16A34A)),
                  ),
                );
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Text('Gagal memuat daftar alamat'),
                );
              }
              final docs = snapshot.data!.docs;
              if (docs.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Text(
                    'Anda belum memiliki alamat lain yang tersimpan.',
                  ),
                );
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'Pilih Alamat Pengambilan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A2E1D),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data = docs[index].data() as Map<String, dynamic>;
                        final idAlamat = docs[index].id;
                        final namaAlamat = data['nama_alamat'] ?? 'Tanpa Nama';
                        final isUtama = data['is_alamat_utama'] == true;

                        return ListTile(
                          leading: Icon(
                            Icons.location_on,
                            color: _idAlamatUtama == idAlamat
                                ? const Color(0xFF16A34A)
                                : const Color(0xFF9CA3AF),
                          ),
                          title: Text(
                            namaAlamat,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: isUtama ? const Text('Alamat Utama') : null,
                          trailing: _idAlamatUtama == idAlamat
                              ? const Icon(
                                  Icons.check_circle,
                                  color: Color(0xFF16A34A),
                                )
                              : null,
                          onTap: () {
                            setState(() {
                              _idAlamatUtama = idAlamat;
                              _namaAlamatUtama = namaAlamat;
                            });
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  int get _jumlahFotoValid => _currentImages.where((img) => img != null).length;

  bool get _hasKategori {
    if (_selectedCategories.isNotEmpty) return true;
    if (_lainnyaControllers.any((c) => c.text.trim().isNotEmpty)) return true;
    return false;
  }

  bool get _isFormValid =>
      _jumlahFotoValid > 0 &&
      _hasKategori &&
      _beratController.text.trim().isNotEmpty &&
      _idAlamatUtama != null;

  Future<void> _updatePostingan() async {
    setState(() => _isSubmitting = true);

    try {
      final List<String> finalUrls = [];
      final List<File> filesToUpload = [];

      // Memisahkan mana foto yang masih pakai link lama, dan mana foto file lokal baru
      for (var item in _currentImages) {
        if (item is String) {
          finalUrls.add(item);
        } else if (item is File) {
          filesToUpload.add(item);
        }
      }

      // Upload file baru ke ImgBB
      if (filesToUpload.isNotEmpty) {
        final imgbbService = ImgbbService();
        final List<String> newUrls = await imgbbService.uploadBeberapaFoto(
          filesToUpload,
        );
        finalUrls.addAll(newUrls);
      }

      final List<Map<String, String>> kategoriSampahData = [];

      for (String cat in _selectedCategories) {
        kategoriSampahData.add({'kategori_baku': cat, 'kategori_lainnya': ''});
      }

      for (var controller in _lainnyaControllers) {
        if (controller.text.trim().isNotEmpty) {
          kategoriSampahData.add({
            'kategori_baku': 'Lainnya',
            'kategori_lainnya': controller.text.trim(),
          });
        }
      }

      double beratMurni =
          double.tryParse(_beratController.text.trim().replaceAll(',', '.')) ??
          0.0;
      if (_satuanPilihan == 'Gram') {
        beratMurni = beratMurni / 1000;
      }

      // UPDATE dokumen lama
      await FirebaseFirestore.instance
          .collection('postingan')
          .doc(widget.postinganId)
          .update({
            'id_alamat': _idAlamatUtama,
            'kategori_sampah': kategoriSampahData,
            'berat_kg': beratMurni,
            'foto_urls': finalUrls,
            'status':
                'Tersedia', // <-- Otomatis kembali dilempar ke beranda publik
            'waktu_diubah': FieldValue.serverTimestamp(),
          });

      if (mounted) {
        Navigator.pop(context); // Kembali ke halaman Postingan Saya
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Perubahan berhasil disimpan! 🌿'),
            backgroundColor: Color(0xFF16A34A),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan perubahan: $e'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingData) {
      return const Scaffold(
        backgroundColor: Color(0xFFF0FDF4),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF16A34A)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        title: const Text(
          'Edit Postingan',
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
            _buildSectionTitle('Lokasi Pengambilan'),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.location_on,
                      color: Color(0xFF16A34A),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _namaAlamatUtama,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const Text(
                          'Alamat yang dipilih · aktif',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _showGantiAlamatModal,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDCFCE7),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text(
                      'Ganti',
                      style: TextStyle(
                        color: Color(0xFF16A34A),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            _buildSectionTitle('Foto Sampah (1-3 foto)'),
            Row(
              children: List.generate(3, (index) {
                final item = _currentImages[index];
                final hasImage = item != null;

                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: index < 2 ? 8 : 0),
                    child: InkWell(
                      onTap: () {
                        if (!hasImage) _showPickerModal(index);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 90,
                        decoration: BoxDecoration(
                          color: hasImage ? Colors.black12 : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: hasImage
                                ? const Color(0xFF16A34A)
                                : const Color(0xFFE5E7EB),
                            width: hasImage ? 1.5 : 1,
                          ),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (hasImage)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(11),
                                // Menyesuaikan tampilan berdasarkan tipe data (Network vs File)
                                child: item is String
                                    ? Image.network(item, fit: BoxFit.cover)
                                    : Image.file(
                                        item as File,
                                        fit: BoxFit.cover,
                                      ),
                              )
                            else
                              const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.camera_alt_outlined,
                                    color: Color(0xFF9CA3AF),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Tambah',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF9CA3AF),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            if (hasImage)
                              Positioned(
                                top: 4,
                                right: 4,
                                child: InkWell(
                                  onTap: () => setState(
                                    () => _currentImages[index] = null,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            Text(
              _jumlahFotoValid > 0
                  ? '✔️ $_jumlahFotoValid foto dipilih'
                  : '⚠️ Wajib mengisi minimal 1 foto',
              style: TextStyle(
                fontSize: 11,
                color: _jumlahFotoValid > 0
                    ? const Color(0xFF15803D)
                    : const Color(0xFFDC2626),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),

            _buildSectionTitle('Estimasi Berat Sampah'),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _beratController,
                    keyboardType: TextInputType.number,
                    onChanged: (value) => setState(() {}),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hintText: _satuanPilihan == 'Gram'
                          ? 'Misal: 500'
                          : 'Misal: 2.5',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFF16A34A)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _satuanPilihan,
                        isExpanded: true,
                        icon: const Icon(
                          Icons.arrow_drop_down,
                          color: Color(0xFF6B7280),
                        ),
                        items: ['Kilogram', 'Gram'].map((String val) {
                          return DropdownMenuItem<String>(
                            value: val,
                            child: Text(
                              val,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A2E1D),
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() => _satuanPilihan = newValue);
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            _buildSectionTitle('Kategori Sampah (bisa lebih dari 1)'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ..._categories.map((cat) {
                  final isSelected = _selectedCategories.contains(cat);
                  return InkWell(
                    onTap: () => _toggleCategory(cat),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFDCFCE7)
                            : Colors.white,
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF16A34A)
                              : const Color(0xFFE5E7EB),
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSelected
                                ? Icons.check_box
                                : Icons.check_box_outline_blank,
                            color: isSelected
                                ? const Color(0xFF16A34A)
                                : const Color(0xFFD1D5DB),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            cat,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected
                                  ? const Color(0xFF1A2E1D)
                                  : const Color(0xFF4B5563),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                InkWell(
                  onTap: _tambahLainnya,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, color: Color(0xFF6B7280), size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Lainnya',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF4B5563),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ...List.generate(_lainnyaControllers.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _lainnyaControllers[index],
                        onChanged: (value) => setState(() {}),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          hintText: 'Tulis jenis sampah lainnya...',
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFE5E7EB),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFF16A34A),
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.remove_circle_outline,
                        color: Colors.red,
                      ),
                      onPressed: () => _hapusLainnya(index),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
        ),
        child: ElevatedButton(
          onPressed: (_isFormValid && !_isSubmitting) ? _updatePostingan : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF16A34A),
            disabledBackgroundColor: const Color(0xFFE5E7EB),
            foregroundColor: Colors.white,
            disabledForegroundColor: const Color(0xFF9CA3AF),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 0,
          ),
          child: _isSubmitting
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text(
                  'Simpan Perubahan',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1A2E1D),
        ),
      ),
    );
  }
}
