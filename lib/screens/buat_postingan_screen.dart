import 'package:flutter/material.dart';

class BuatPostinganScreen extends StatefulWidget {
  const BuatPostinganScreen({super.key});

  @override
  State<BuatPostinganScreen> createState() => _BuatPostinganScreenState();
}

class _BuatPostinganScreenState extends State<BuatPostinganScreen> {
  final TextEditingController _beratController = TextEditingController();
  final Set<String> _selectedCategories = {};
  
  // Variabel untuk melacak apakah foto sudah diisi
  int _jumlahFoto = 0;

  final List<String> _categories = [
    'Sisa Nasi & Roti', 'Sisa Sayur', 'Kulit & Ampas Buah', 'Ampas Kelapa',
    'Ampas Tahu/Kedelai', 'Ampas Kopi/Teh', 'Sisa Ikan/Daging', 'Cangkang Telur',
    'Minyak Jelantah', 'Sisa Buah Busuk', 'Daun & Ranting', 'Sekam/Dedak Padi'
  ];

  @override
  void dispose() {
    _beratController.dispose();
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

  // Fungsi simulasi tambah foto saat kotak foto ditekan
  void _tambahFotoSimulasi() {
    setState(() {
      if (_jumlahFoto < 3) {
        _jumlahFoto++;
      } else {
        _jumlahFoto = 0; // Reset jika sudah 3
      }
    });
  }

  // Pengecekan apakah syarat wajib sudah terpenuhi
  bool get _isFormValid => _jumlahFoto > 0 && _selectedCategories.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDF4),
      appBar: AppBar(
        title: const Text('Buat Postingan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Color(0xFF1A2E1D)),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(color: const Color(0xFFE5E7EB), height: 1)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Lokasi Pengambilan'),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5E7EB))),
              child: Row(
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.location_on, color: Color(0xFF16A34A), size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Rumah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Text('Alamat yang dipilih · aktif', style: TextStyle(fontSize: 11, color: Color(0xFF6B7280))),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDCFCE7), elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 12)),
                    child: const Text('Ganti', style: TextStyle(color: Color(0xFF16A34A), fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            _buildSectionTitle('Foto Sampah (1-3 foto) *'),
            Row(
              children: List.generate(3, (index) => Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: index < 2 ? 8 : 0),
                  child: InkWell(
                    onTap: _tambahFotoSimulasi,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 90,
                      decoration: BoxDecoration(
                        color: index < _jumlahFoto ? const Color(0xFFDCFCE7) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: index < _jumlahFoto ? const Color(0xFF16A34A) : const Color(0xFFE5E7EB), width: index < _jumlahFoto ? 1.5 : 1),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            index < _jumlahFoto ? Icons.check_circle : Icons.camera_alt_outlined, 
                            color: index < _jumlahFoto ? const Color(0xFF16A34A) : const Color(0xFF9CA3AF)
                          ),
                          const SizedBox(height: 4),
                          Text(
                            index < _jumlahFoto ? 'Terisi' : 'Tambah', 
                            style: TextStyle(fontSize: 11, color: index < _jumlahFoto ? const Color(0xFF15803D) : const Color(0xFF9CA3AF), fontWeight: FontWeight.bold)
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )),
            ),
            const SizedBox(height: 8),
            Text(
              _jumlahFoto > 0 ? '✔️ $_jumlahFoto foto dipilih (ketuk kotak untuk mengubah)' : '⚠️ Wajib mengisi minimal 1 foto (ketuk kotak untuk mengisi)',
              style: TextStyle(fontSize: 11, color: _jumlahFoto > 0 ? const Color(0xFF15803D) : const Color(0xFFDC2626), fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 20),

            _buildSectionTitle('Berat Sampah * (Kg)'),
            TextFormField(
              controller: _beratController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                filled: true, fillColor: Colors.white,
                hintText: 'Misal: 2.5',
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF16A34A))),
              ),
            ),
            const SizedBox(height: 20),

            _buildSectionTitle('Kategori Sampah * (bisa lebih dari 1)'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((cat) {
                final isSelected = _selectedCategories.contains(cat);
                return InkWell(
                  onTap: () => _toggleCategory(cat),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFDCFCE7) : Colors.white,
                      border: Border.all(color: isSelected ? const Color(0xFF16A34A) : const Color(0xFFE5E7EB)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(isSelected ? Icons.check_box : Icons.check_box_outline_blank, color: isSelected ? const Color(0xFF16A34A) : const Color(0xFFD1D5DB), size: 18),
                        const SizedBox(width: 8),
                        Text(cat, style: TextStyle(fontSize: 12, color: isSelected ? const Color(0xFF1A2E1D) : const Color(0xFF4B5563))),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFE5E7EB)))),
        child: ElevatedButton(
          onPressed: _isFormValid
              ? () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Postingan berhasil disubmit!')));
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF16A34A),
            disabledBackgroundColor: const Color(0xFFE5E7EB), // Warna abu-abu jika belum valid
            foregroundColor: Colors.white,
            disabledForegroundColor: const Color(0xFF9CA3AF),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
          child: const Text('Submit Postingan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A2E1D))),
    );
  }
}