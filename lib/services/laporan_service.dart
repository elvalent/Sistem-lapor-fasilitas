import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

Stream<QuerySnapshot> laporanStream() =>
    FirebaseFirestore.instance.collection('laporan').orderBy('waktu', descending: true).snapshots();

Future<void> uploadFotoBackground(String docId, Uint8List bytes) async {
  final doc = FirebaseFirestore.instance.collection('laporan').doc(docId);
  try {
    final ref = FirebaseStorage.instance.ref().child('foto_laporan/$docId.jpg');
    await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
    final url = await ref.getDownloadURL();
    await doc.update({'fotoUrl': url, 'fotoStatus': 'ok'});
  } catch (_) {
    try {
      await doc.update({'fotoStatus': 'gagal'});
    } catch (_) {}
  }
}