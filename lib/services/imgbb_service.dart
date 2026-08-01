import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_keys.dart';

class ImgbbService {
  // Ganti dengan API key kamu dari imgbb.com — JANGAN commit key asli ke GitHub,
  // ambil dari file config terpisah (sesuai kesepakatan kita di 13f)
  static const String _apiKey = ApiKeys.imgbb;

  static const List<String> _formatDiterima = [
    'jpg',
    'jpeg',
    'png',
    'gif',
    'bmp',
    'webp',
  ];
  static const int _maksUkuranBytes = 32 * 1024 * 1024; // 32 MB

  /// Upload SATU file foto ke ImgBB, return URL kalau berhasil, null kalau gagal.
  Future<String?> uploadFoto(File file) async {
    // 1. Validasi format SEBELUM upload
    final ekstensi = file.path.split('.').last.toLowerCase();
    if (!_formatDiterima.contains(ekstensi)) {
      throw Exception(
        'Format tidak didukung. Gunakan: ${_formatDiterima.join(", ")}',
      );
    }

    // 2. Validasi ukuran SEBELUM upload
    final ukuranBytes = await file.length();
    if (ukuranBytes > _maksUkuranBytes) {
      throw Exception('Ukuran foto melebihi 32 MB');
    }

    try {
      final bytes = await file.readAsBytes();
      final base64Image = base64Encode(bytes);

      final response = await http
          .post(
            Uri.parse('https://api.imgbb.com/1/upload?key=$_apiKey'),
            body: {'image': base64Image},
          )
          .timeout(const Duration(seconds: 30)); // jangan tunggu tanpa batas

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data']['url'] as String;
      } else {
        throw Exception('Upload gagal (status ${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Gagal unggah foto: $e');
    }
  }

  /// Upload BEBERAPA foto sekaligus (1-3 foto sesuai batasan postingan).
  /// Kalau salah satu gagal, langsung berhenti dan lempar error
  /// (supaya user tahu foto mana yang bermasalah, bukan diam-diam skip).
  Future<List<String>> uploadBeberapaFoto(List<File> files) async {
    if (files.isEmpty || files.length > 3) {
      throw Exception('Jumlah foto harus 1-3');
    }

    final List<String> urls = [];
    for (final file in files) {
      final url = await uploadFoto(file);
      if (url != null) urls.add(url);
    }
    return urls;
  }
}
