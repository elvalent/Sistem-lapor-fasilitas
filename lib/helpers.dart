import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'theme.dart';

Color warnaStatus(String s) {
  if (s == 'Selesai') return Colors.green;
  if (s == 'Ditolak') return Colors.red;
  if (s == 'Diverifikasi') return Colors.blue;
  if (s == 'Dikerjakan') return Colors.purple;
  return Colors.orange;
}

String nextStatus(String s) {
  int idx = tahapList.indexOf(s);
  if (idx == -1 || idx >= 3) return 'Selesai';
  return tahapList[idx + 1];
}

IconData ikonKategori(String k) {
  switch (k) {
    case 'Fasilitas': return Icons.chair_alt;
    case 'Kebersihan': return Icons.cleaning_services;
    case 'Keamanan': return Icons.shield_outlined;
    default: return Icons.more_horiz;
  }
}

bool isAktif(String status) => status != 'Selesai' && status != 'Ditolak';

String waktuRelatif(dynamic ts) {
  if (ts is! Timestamp) return 'Baru saja';
  final t = ts.toDate();
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'Baru saja';
  if (d.inMinutes < 60) return '${d.inMinutes} menit lalu';
  if (d.inHours < 24) return '${d.inHours} jam lalu';
  if (d.inDays < 7) return '${d.inDays} hari lalu';
  return '${t.day}/${t.month}/${t.year}';
}

void showMsg(BuildContext context, String text, {Color? color}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), backgroundColor: color, behavior: SnackBarBehavior.floating));
}