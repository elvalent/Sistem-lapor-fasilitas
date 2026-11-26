import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme.dart';
import '../services/laporan_service.dart';
import '../widgets/laporan_card.dart';

class BerandaPage extends StatefulWidget {
  @override
  _BerandaPageState createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  late final Stream<QuerySnapshot> _stream = laporanStream();
  String _filter = 'Semua';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: ['Semua', 'Dilaporkan', 'Diverifikasi', 'Dikerjakan', 'Selesai', 'Ditolak'].map((s) {
              bool aktif = _filter == s;
              return Padding(
                padding: EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(s),
                  selected: aktif,
                  selectedColor: kBiru,
                  labelStyle: TextStyle(color: aktif ? Colors.white : Colors.black, fontWeight: aktif ? FontWeight.bold : FontWeight.normal),
                  onSelected: (_) => setState(() => _filter = s),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _stream,
            builder: (context, snapshot) {
              if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
              if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return Center(child: Text('Belum ada laporan.'));

              var docs = snapshot.data!.docs.where((d) {
                if (_filter == 'Semua') return true;
                var data = d.data() as Map<String, dynamic>;
                return (data['status'] ?? 'Dilaporkan') == _filter;
              }).toList();

              return DaftarLaporan(
                  docs: docs,
                  isPJ: false,
                  kosong: _filter == 'Semua' ? 'Belum ada laporan.' : 'Belum ada laporan yang $_filter',
                  ikon: Icons.inbox_outlined);
            },
          ),
        ),
      ],
    );
  }
}