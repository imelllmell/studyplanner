import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _db.collection('users').doc(uid);

  Stream<List<Map<String, dynamic>>> pantau(String uid, String koleksi) =>
      _user(uid)
          .collection(koleksi)
          .snapshots()
          // Cache Firestore yang masih kosong tidak boleh menimpa SQLite.
          .where((s) =>
              !s.metadata.isFromCache ||
              s.docs.isNotEmpty ||
              s.docChanges.isNotEmpty)
          .map((s) => s.docs.map((d) => d.data()).toList());

  void simpan(String uid, String koleksi, Map<String, Object?> data) {
    final id = (data['id'] ??= DateTime.now().microsecondsSinceEpoch);
    _user(uid).collection(koleksi).doc('$id').set(data).catchError(_catat);
  }

  void hapus(String uid, String koleksi, int id) {
    _user(uid).collection(koleksi).doc('$id').delete().catchError(_catat);
  }

  Future<Map<String, dynamic>?> ambilProfil(String uid) async =>
      (await _user(uid).get()).data();

  void simpanProfil(String uid, Map<String, Object?> profil) {
    _user(uid).set(profil, SetOptions(merge: true)).catchError(_catat);
  }

  void _catat(Object e) => debugPrint('FIRESTORE ERROR: $e');
}