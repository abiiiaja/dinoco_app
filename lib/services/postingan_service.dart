import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PostinganService {
  final _postinganRef = FirebaseFirestore.instance.collection('postingan');

  /// Untuk sisi PENAMPUNG — semua postingan berstatus "Tersedia",
  /// dibatasi 100 terbaru (sesuai keputusan pagination 13h).
  /// Pakai snapshots() (bukan get()) supaya sekalian jadi Realtime Listener —
  /// dua tugas checklist selesai sekaligus.
  Stream<QuerySnapshot<Map<String, dynamic>>> streamListPostingan() {
    return _postinganRef
        .where('status', isEqualTo: 'Tersedia')
        .orderBy('waktu_dibuat', descending: true)
        .limit(100)
        .snapshots();
  }

  /// Untuk sisi PENYEDIA — semua postingan milik user yang sedang login,
  /// SEMUA status (dipakai untuk 3 tab: Tersedia/Diklaim/Selesai,
  /// filtering per tab dilakukan di UI, bukan di sini).
  Stream<QuerySnapshot<Map<String, dynamic>>> streamPostinganSaya() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _postinganRef
        .where('uid_penyedia', isEqualTo: uid)
        .orderBy('waktu_dibuat', descending: true)
        .snapshots();
  }

  /// Ambil alamat UTAMA milik user tertentu (dipakai sebagai titik acuan jarak)
  Future<Map<String, dynamic>?> ambilAlamatUtama(String uid) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('alamat')
        .where('is_alamat_utama', isEqualTo: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return snapshot.docs.first.data();
  }

  /// Ambil alamat SPESIFIK milik penyedia (dipakai untuk tahu lokasi postingan)
  Future<Map<String, dynamic>?> ambilAlamatById(
    String idPenyedia,
    String idAlamat,
  ) async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(idPenyedia)
        .collection('alamat')
        .doc(idAlamat)
        .get();

    return doc.data();
  }
}
