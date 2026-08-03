import 'dart:math';

class LokasiService {
  /// Menghitung jarak antara dua titik koordinat menggunakan rumus Haversine.
  /// Mengembalikan jarak dalam KILOMETER.
  double hitungJarak(double lat1, double lon1, double lat2, double lon2) {
    const R = 6371; // radius bumi dalam km

    final dLat = _derajatKeRadian(lat2 - lat1);
    final dLon = _derajatKeRadian(lon2 - lon1);

    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_derajatKeRadian(lat1)) *
            cos(_derajatKeRadian(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return R * c;
  }

  double _derajatKeRadian(double derajat) => derajat * pi / 180;

  /// Generate link Google Maps langsung dari koordinat.
  /// Dipakai untuk tombol "Lihat Lokasi di Google Maps" di halaman detail postingan.
  String buatLinkGoogleMaps(double latitude, double longitude) {
    return 'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
  }

  /// Format tampilan jarak yang rapi untuk UI (dibulatkan, ada satuan "km").
  /// Contoh: 1.234567 -> "1.2 km"
  String formatJarak(double jarakKm) {
    return '${jarakKm.toStringAsFixed(1)} km';
  }
}
