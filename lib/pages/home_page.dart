import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme.dart';
import 'login_page.dart';
import 'tambah_user_page.dart';
import 'dashboard_pj.dart';
import 'beranda_page.dart';
import 'lapor_page.dart';

class HomePage extends StatefulWidget {
  final String role;
  final String nama;
  HomePage({required this.role, this.nama = 'Mahasiswa'});
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  Future<void> _logout() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Keluar?'),
        content: Text('Kamu akan kembali ke halaman login.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text('Keluar', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ya == true) {
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isPJ = widget.role == 'Penanggung Jawab';
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kBiru,
        elevation: 0,
        title: Text(isPJ ? 'Dashboard Penanggung Jawab' : 'LaporFas UNPAM - ${widget.nama}', style: TextStyle(color: Colors.white, fontSize: 16)),
        actions: [
          if (isPJ)
            IconButton(tooltip: 'Tambah User', icon: Icon(Icons.person_add, color: Colors.white), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TambahUserPage()))),
          IconButton(tooltip: 'Keluar', icon: Icon(Icons.logout, color: Colors.white), onPressed: _logout)
        ],
      ),
      body: isPJ
          ? DashboardPJ()
          : IndexedStack(index: _index, children: [
              BerandaPage(),
              LaporPage(onKirim: () => setState(() => _index = 0), namaPelapor: widget.nama),
            ]),
      bottomNavigationBar: isPJ
          ? null
          : BottomNavigationBar(
              currentIndex: _index,
              selectedItemColor: kBiru,
              onTap: (i) => setState(() => _index = i),
              items: [
                BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
                BottomNavigationBarItem(icon: Icon(Icons.add_circle), label: 'Lapor'),
              ],
            ),
    );
  }
}