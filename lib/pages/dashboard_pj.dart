import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme.dart';
import '../helpers.dart';
import '../services/laporan_service.dart';
import '../widgets/stat_card.dart';
import '../widgets/laporan_card.dart';

class DashboardPJ extends StatefulWidget {
  @override
  _DashboardPJState createState() => _DashboardPJState();
}

class _DashboardPJState extends State<DashboardPJ> {
  late final Stream<QuerySnapshot> _stream = laporanStream();
  String _filterAktif = 'Semua';
  String _search = '';

  String _statusDoc(QueryDocumentSnapshot d) {
    final data = d.data() as Map<String, dynamic>;
    return (data['status'] ?? 'Dilaporkan') as String;
  }

  bool _cocokSearch(QueryDocumentSnapshot d) {
    if (_search.isEmpty) return true;
    final data = d.data() as Map<String, dynamic>;
    final judul = (data['judul'] ?? '').toString().toLowerCase();
    final lokasi = (data['lokasi'] ?? '').toString().toLowerCase();
    final pelapor = (data['pelapor'] ?? '').toString().toLowerCase();
    return judul.contains(_search) || lokasi.contains(_search) || pelapor.contains(_search);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
        if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());

        final all = snapshot.data?.docs ?? [];
        final aktif = all.where((d) => isAktif(_statusDoc(d))).toList();
        final selesai = all.where((d) => _statusDoc(d) == 'Selesai').toList();
        final ditolak = all.where((d) => _statusDoc(d) == 'Ditolak').toList();
        final diproses = all.length - ditolak.length;
        final persen = diproses == 0 ? 0.0 : selesai.length / diproses;

        int hitung(String s) => aktif.where((d) => _statusDoc(d) == s).length;
        var aktifTampil = _filterAktif == 'Semua' ? aktif : aktif.where((d) => _statusDoc(d) == _filterAktif).toList();
        aktifTampil = aktifTampil.where(_cocokSearch).toList();
        final selesaiTampil = selesai.where(_cocokSearch).toList();
        final ditolakTampil = ditolak.where(_cocokSearch).toList();

        return DefaultTabController(
          length: 3,
          child: Column(children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(16, 4, 16, 16),
              decoration: BoxDecoration(color: kBiru, borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24))),
              child: Column(children: [
                Row(children: [
                  Expanded(child: StatCard(icon: Icons.warning_amber_rounded, label: 'Masalah Ada', value: aktif.length, warna: Colors.orange)),
                  SizedBox(width: 12),
                  Expanded(child: StatCard(icon: Icons.check_circle_outline, label: 'Sudah Selesai', value: selesai.length, warna: Colors.green)),
                ]),
                SizedBox(height: 14),
                Row(children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(value: persen, minHeight: 8, backgroundColor: Colors.white24, valueColor: AlwaysStoppedAnimation<Color>(Colors.greenAccent)),
                    ),
                  ),
                  SizedBox(width: 10),
                  Text('${(persen * 100).round()}% terselesaikan', style: TextStyle(color: Colors.white, fontSize: 12)),
                ]),
              ]),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: TextField(
                onChanged: (v) => setState(() => _search = v.toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Cari judul / lokasi / pelapor...',
                  prefixIcon: Icon(Icons.search, color: kBiru),
                  filled: true,
                  fillColor: Colors.grey.shade200,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  contentPadding: EdgeInsets.symmetric(vertical: 0),
                ),
              ),
            ),
            TabBar(
              labelColor: kBiru,
              unselectedLabelColor: Colors.grey,
              indicatorColor: kBiru,
              labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              tabs: [
                Tab(text: 'Masalah Ada (${aktif.length})'),
                Tab(text: 'Selesai (${selesai.length})'),
                Tab(text: 'Ditolak (${ditolak.length})'),
              ],
            ),
            Expanded(
              child: TabBarView(children: [
                Column(children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: ['Semua', 'Dilaporkan', 'Diverifikasi', 'Dikerjakan'].map((s) {
                        bool on = _filterAktif == s;
                        int n = s == 'Semua' ? aktif.length : hitung(s);
                        return Padding(
                          padding: EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text('$s ($n)'),
                            selected: on,
                            selectedColor: kBiru,
                            labelStyle: TextStyle(color: on ? Colors.white : Colors.black, fontWeight: on ? FontWeight.bold : FontWeight.normal),
                            onSelected: (_) => setState(() => _filterAktif = s),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  Expanded(child: DaftarLaporan(docs: aktifTampil, isPJ: true, kosong: 'Tidak ada masalah yang sedang berjalan.', ikon: Icons.thumb_up_alt_outlined)),
                ]),
                DaftarLaporan(docs: selesaiTampil, isPJ: true, kosong: 'Belum ada masalah yang diselesaikan.', ikon: Icons.hourglass_empty),
                DaftarLaporan(docs: ditolakTampil, isPJ: true, kosong: 'Tidak ada laporan yang ditolak.', ikon: Icons.inbox_outlined),
              ]),
            ),
          ]),
        );
      },
    );
  }
}