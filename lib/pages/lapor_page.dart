import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../theme.dart';
import '../helpers.dart';
import '../services/laporan_service.dart';

class LaporPage extends StatefulWidget {
  final VoidCallback onKirim;
  final String namaPelapor;
  LaporPage({required this.onKirim, this.namaPelapor = 'Mahasiswa'});
  @override
  _LaporPageState createState() => _LaporPageState();
}

class _LaporPageState extends State<LaporPage> {
  final _judul = TextEditingController();
  final _lokasi = TextEditingController();
  final _deskripsi = TextEditingController();
  String _kategori = 'Fasilitas';
  Uint8List? _fotoBytes;
  bool _loading = false;

  @override
  void dispose() {
    _judul.dispose();
    _lokasi.dispose();
    _deskripsi.dispose();
    super.dispose();
  }

  void _pilihSumberFoto() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(height: 8),
          ListTile(leading: Icon(Icons.photo_camera, color: kBiru), title: Text('Ambil foto'), onTap: () { Navigator.pop(context); _pickFoto(ImageSource.camera); }),
          ListTile(leading: Icon(Icons.photo_library, color: kBiru), title: Text('Pilih dari galeri'), onTap: () { Navigator.pop(context); _pickFoto(ImageSource.gallery); }),
          SizedBox(height: 8),
        ]),
      ),
    );
  }

  Future<void> _pickFoto(ImageSource sumber) async {
    try {
      final f = await ImagePicker().pickImage(source: sumber, maxWidth: 800, maxHeight: 800, imageQuality: 70);
      if (f == null) return;
      final bytes = await f.readAsBytes();
      if (!mounted) return;
      setState(() => _fotoBytes = bytes);
    } catch (e) {
      if (mounted) showMsg(context, 'Tidak bisa membuka foto: $e', color: Colors.red);
    }
  }

  Future<void> _kirim() async {
    if (_judul.text.trim().isEmpty || _lokasi.text.trim().isEmpty || _deskripsi.text.trim().isEmpty) {
      showMsg(context, 'Judul, Lokasi, dan Deskripsi wajib diisi!', color: Colors.orange);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      final bytes = _fotoBytes;
      final ref = await FirebaseFirestore.instance.collection('laporan').add({
        'judul': _judul.text.trim(),
        'kategori': _kategori,
        'lokasi': _lokasi.text.trim(),
        'deskripsi': _deskripsi.text.trim(),
        'pelapor': widget.namaPelapor,
        'status': 'Dilaporkan',
        'fotoUrl': '',
        'fotoStatus': bytes != null ? 'uploading' : 'none',
        'waktu': FieldValue.serverTimestamp(),
      }).timeout(Duration(seconds: 20));

      if (bytes != null) unawaited(uploadFotoBackground(ref.id, bytes));

      if (!mounted) return;
      _judul.clear();
      _lokasi.clear();
      _deskripsi.clear();
      setState(() {
        _kategori = 'Fasilitas';
        _fotoBytes = null;
      });
      showMsg(context, bytes != null ? 'Laporan terkirim! Foto sedang diunggah...' : 'Laporan terkirim!', color: Colors.green);
      widget.onKirim();
    } on TimeoutException {
      if (mounted) showMsg(context, 'Koneksi lambat. Cek internet lalu coba lagi.', color: Colors.orange);
    } catch (e) {
      if (mounted) showMsg(context, 'Gagal kirim: $e', color: Colors.red);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _dec(String label, {String? hint, IconData? icon}) => InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon == null ? null : Icon(icon, color: kBiru),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Buat Laporan Baru', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kBiruTua)),
        Text('Ceritakan kendala fasilitas yang kamu temui.', style: TextStyle(color: Colors.grey, fontSize: 13)),
        SizedBox(height: 18),
        Text('Kategori', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: kategoriList.map((k) {
            bool on = _kategori == k;
            return ChoiceChip(
              avatar: Icon(ikonKategori(k), size: 16, color: on ? Colors.white : kBiru),
              label: Text(k),
              selected: on,
              selectedColor: kBiru,
              showCheckmark: false,
              labelStyle: TextStyle(color: on ? Colors.white : Colors.black, fontWeight: on ? FontWeight.bold : FontWeight.normal),
              onSelected: (_) => setState(() => _kategori = k),
            );
          }).toList(),
        ),
        SizedBox(height: 16),
        TextField(controller: _judul, maxLength: 60, textInputAction: TextInputAction.next, decoration: _dec('Judul Laporan', hint: 'Contoh: AC ruang 3.2 tidak dingin', icon: Icons.title)),
        SizedBox(height: 4),
        TextField(controller: _lokasi, maxLength: 50, textInputAction: TextInputAction.next, decoration: _dec('Lokasi', hint: 'Contoh: Gedung A lantai 3', icon: Icons.place_outlined)),
        SizedBox(height: 4),
        TextField(controller: _deskripsi, maxLines: 4, maxLength: 300, decoration: _dec('Deskripsi', hint: 'Jelaskan masalahnya...', icon: Icons.notes)),
        SizedBox(height: 8),
        Text('Foto Bukti (opsional)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        SizedBox(height: 6),
        if (_fotoBytes == null)
          GestureDetector(
            onTap: _pilihSumberFoto,
            child: Container(
              width: double.infinity,
              height: 120,
              decoration: BoxDecoration(color: kBiruMuda, borderRadius: BorderRadius.circular(12), border: Border.all(color: kBiru)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.add_a_photo, size: 34, color: kBiru),
                SizedBox(height: 6),
                Text('Tambah Foto', style: TextStyle(fontWeight: FontWeight.bold, color: kBiru)),
                Text('Kamera atau galeri', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ]),
            ),
          )
        else
          Stack(children: [
            ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.memory(_fotoBytes!, height: 180, width: double.infinity, fit: BoxFit.cover)),
            Positioned(
              top: 8,
              right: 8,
              child: Row(children: [
                _BulatIcon(icon: Icons.edit, onTap: _pilihSumberFoto),
                SizedBox(width: 8),
                _BulatIcon(icon: Icons.close, onTap: () => setState(() => _fotoBytes = null)),
              ]),
            ),
            Positioned(
              left: 8,
              bottom: 8,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
                child: Text('${(_fotoBytes!.lengthInBytes / 1024).round()} KB', style: TextStyle(color: Colors.white, fontSize: 11)),
              ),
            ),
          ]),
        SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kBiru, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: _loading ? null : _kirim,
            child: _loading
                ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                    SizedBox(width: 10),
                    Text('MENGIRIM...', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ])
                : Text('KIRIM LAPORAN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ),
      ]),
    );
  }
}

class _BulatIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  _BulatIcon({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(radius: 16, backgroundColor: Colors.black54, child: Icon(icon, size: 18, color: Colors.white)),
    );
  }
}