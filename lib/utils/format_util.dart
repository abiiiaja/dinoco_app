class FormatUtil {
  /// Ubah Timestamp Firestore jadi teks relatif: "2 jam lalu", "3 hari lalu", dst.
  static String waktuLalu(DateTime waktuPosting) {
    final selisih = DateTime.now().difference(waktuPosting);

    if (selisih.inMinutes < 1) return 'Baru saja';
    if (selisih.inMinutes < 60) return '${selisih.inMinutes} menit lalu';
    if (selisih.inHours < 24) return '${selisih.inHours} jam lalu';
    if (selisih.inDays < 7) return '${selisih.inDays} hari lalu';
    if (selisih.inDays < 30) {
      return '${(selisih.inDays / 7).floor()} minggu lalu';
    }
    return '${(selisih.inDays / 30).floor()} bulan lalu';
  }
}
