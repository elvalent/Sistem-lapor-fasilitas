import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../theme.dart';
import '../helpers.dart';
import '../services/laporan_service.dart';

class DaftarLaporan extends StatelessWidget {
  final List<QueryDocumentSnapshot> docs;
  final bool isPJ;
  final String kosong;
  final IconData ikon;
  DaftarLaporan({required this.docs, required this.isPJ, required this.kosong, required this.ikon});

  @override
  Widget build(BuildContext context) {
    if (docs.isEmpty) {
      return Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(ikon, size: 50, color: Colors.grey),
        SizedBox(height: 10),
        Text(kosong, style: TextStyle(color: Colors.grey)),
      ]));
    }
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: docs.length,
      itemBuilder: (context, i) => LaporanCard(key: ValueKey(docs[i].id), doc: docs[i], isPJ: isPJ),
    );
  }
}

class LaporanCard extends StatelessWidget {
  final QueryDocumentSnapshot doc;
  final bool isPJ;
  LaporanCard({Key? key, required this.doc, required this.isPJ}) : super(key: key);

  Future<void> _ubahStatus(BuildContext context, String status) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await FirebaseFirestore.instance.collection('laporan').doc(doc.id).update({'status': status});
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Status diubah menjadi $status'), behavior: SnackBarBehavior.floating));
    } catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Gagal mengubah status: $e'), backgroundColor: Colors.red, behavior: SnackBarBehavior.floating));
    }
  }

  Future<void> _konfirmasiTolak(BuildContext context) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Tolak laporan?'),
        content: Text('Laporan yang ditolak tidak akan diproses lagi.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text('Tolak', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ya == true) _ubahStatus(context, 'Ditolak');
  }

  Future<void> _retryFoto(BuildContext context) async {
    try {
      final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, maxHeight: 800, imageQuality: 70);
      if (f == null) return;
      final bytes = await f.readAsBytes();
      await FirebaseFirestore.instance.collection('laporan').doc(doc.id).update({'fotoStatus': 'uploading'});
      unawaited(uploadFotoBackground(doc.id, bytes));
      showMsg(context, 'Mengunggah ulang foto...');
    } catch (e) {
      showMsg(context, 'Gagal pilih foto: $e', color: Colors.red);
    }
  }

  void _lihatFoto(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(children: [
          Center(child: InteractiveViewer(child: Image.network(url, fit: BoxFit.contain))),
          Positioned(top: 8, right: 8, child: IconButton(icon: Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context))),
        ]),
      ),
    );
  }

  Widget _foto(BuildContext context, String fotoUrl, String fotoStatus) {
    if (fotoStatus == 'uploading') {
      return Container(
        height: 90,
        decoration: BoxDecoration(color: kBiruMuda, borderRadius: BorderRadius.circular(10)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
          SizedBox(width: 10),
          Text('Foto sedang diunggah...', style: TextStyle(color: kBiru, fontSize: 13)),
        ]),
      );
    }
    if (fotoStatus == 'gagal') {
      return Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(10)),
        child: Row(children: [
          Icon(Icons.image_not_supported_outlined, color: Colors.orange, size: 18),
          SizedBox(width: 8),
          Expanded(child: Text('Foto gagal diunggah. Laporan tetap tersimpan.', style: TextStyle(fontSize: 12, color: Colors.orange.shade900))),
          TextButton(onPressed: () => _retryFoto(context), child: Text('Coba Lagi')),
        ]),
      );
    }
    if (fotoUrl.isEmpty) return SizedBox.shrink();
    return GestureDetector(
      onTap: () => _lihatFoto(context, fotoUrl),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          fotoUrl,
          height: 180,
          width: double.infinity,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, p) => p == null ? child : Container(height: 180, color: Colors.grey.shade200, child: Center(child: CircularProgressIndicator())),
          errorBuilder: (_, __, ___) => Container(height: 100, color: Colors.grey.shade200, child: Center(child: Icon(Icons.broken_image))),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = doc.data() as Map<String, dynamic>;
    final String status = data['status'] ?? 'Dilaporkan';
    final String fotoUrl = data['fotoUrl'] ?? '';
    final String fotoStatus = data['fotoStatus'] ?? (fotoUrl.isNotEmpty ? 'ok' : 'none');
    final String kategori = data['kategori'] ?? 'Lainnya';
    int currentStep = tahapList.indexOf(status);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(child: Text(data['judul'] ?? '', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
            SizedBox(width: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: warnaStatus(status), borderRadius: BorderRadius.circular(20)),
              child: Text(status, style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ]),
          SizedBox(height: 6),
          Row(children: [
            Icon(ikonKategori(kategori), size: 14, color: Colors.grey),
            SizedBox(width: 4),
            Expanded(child: Text('$kategori • ${data['lokasi'] ?? '-'}', style: TextStyle(color: Colors.grey, fontSize: 13))),
          ]),
          SizedBox(height: 2),
          Text('${data['pelapor'] ?? 'Mahasiswa'} • ${waktuRelatif(data['waktu'])}', style: TextStyle(color: Colors.grey, fontSize: 11)),
          SizedBox(height: 8),
          Text(data['deskripsi'] ?? ''),
          if (fotoStatus != 'none') ...[SizedBox(height: 10), _foto(context, fotoUrl, fotoStatus)],
          SizedBox(height: 12),
          if (status != 'Ditolak') ...[
            Text('Progress:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            SizedBox(height: 8),
            Row(
              children: List.generate(4, (step) {
                bool done = step <= currentStep;
                bool isLast = step == 3;
                return Expanded(
                  child: Row(children: [
                    Column(children: [
                      CircleAvatar(radius: 13, backgroundColor: done ? warnaStatus(status) : Colors.grey, child: Icon(done ? Icons.check : Icons.circle, size: 12, color: Colors.white)),
                      SizedBox(height: 4),
                      Text(tahapList[step], style: TextStyle(fontSize: 9, fontWeight: done ? FontWeight.bold : FontWeight.normal, color: done ? Colors.black : Colors.grey)),
                    ]),
                    if (!isLast) Expanded(child: Container(height: 2, margin: EdgeInsets.only(bottom: 14), color: step < currentStep ? warnaStatus(status) : Colors.grey.shade300)),
                  ]),
                );
              }),
            )
          ] else
            Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8)),
                child: Row(children: [
                  Icon(Icons.cancel, color: Colors.red, size: 16),
                  SizedBox(width: 6),
                  Text('Laporan Ditolak', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                ])),
          if (isPJ && isAktif(status)) ...[
            SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: kBiru),
                      onPressed: () => _ubahStatus(context, nextStatus(status)),
                      child: Text('Lanjut ke: ${nextStatus(status)}', style: TextStyle(color: Colors.white, fontSize: 12)))),
              SizedBox(width: 8),
              OutlinedButton(onPressed: () => _konfirmasiTolak(context), style: OutlinedButton.styleFrom(foregroundColor: Colors.red), child: Text('Tolak')),
            ])
          ],
        ]),
      ),
    );
  }
}