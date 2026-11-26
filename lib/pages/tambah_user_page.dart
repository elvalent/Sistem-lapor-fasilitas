import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme.dart';
import '../helpers.dart';
import 'login_page.dart';

class TambahUserPage extends StatefulWidget {
  @override
  _TambahUserPageState createState() => _TambahUserPageState();
}

class _TambahUserPageState extends State<TambahUserPage> {
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  String _role = 'Mahasiswa';
  bool _loading = false;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _tambah() async {
    if (_nama.text.trim().isEmpty || _email.text.trim().isEmpty || _pass.text.trim().isEmpty) {
      showMsg(context, 'Semua wajib diisi', color: Colors.orange);
      return;
    }
    if (_pass.text.trim().length < 6) {
      showMsg(context, 'Password minimal 6 karakter', color: Colors.orange);
      return;
    }
    setState(() => _loading = true);
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: _email.text.trim(), password: _pass.text.trim());
      await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
        'nama': _nama.text.trim(),
        'email': _email.text.trim(),
        'role': _role,
      });
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      showMsg(context, 'User $_role berhasil dibuat! Silahkan login ulang sebagai PJ', color: Colors.green);
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => LoginPage()), (r) => false);
    } on FirebaseAuthException catch (e) {
      String msg = 'Gagal';
      if (e.code == 'email-already-in-use') msg = 'Email sudah dipakai';
      if (e.code == 'invalid-email') msg = 'Format email salah';
      if (mounted) showMsg(context, msg, color: Colors.red);
    } catch (e) {
      if (mounted) showMsg(context, 'Gagal: $e', color: Colors.red);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Tambah User Baru'), backgroundColor: kBiru, foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextField(controller: _nama, decoration: InputDecoration(labelText: 'Nama', prefixIcon: Icon(Icons.person, color: kBiru))),
          SizedBox(height: 14),
          TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email, color: kBiru))),
          SizedBox(height: 14),
          TextField(controller: _pass, obscureText: true, decoration: InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock, color: kBiru))),
          SizedBox(height: 14),
          Text('Role', style: TextStyle(fontWeight: FontWeight.bold)),
          Row(children: [
            Expanded(child: RadioListTile(value: 'Mahasiswa', groupValue: _role, title: Text('Mahasiswa'), onChanged: (v) => setState(() => _role = v.toString()))),
            Expanded(child: RadioListTile(value: 'Penanggung Jawab', groupValue: _role, title: Text('PJ'), onChanged: (v) => setState(() => _role = v.toString()))),
          ]),
          SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: _loading ? null : _tambah, style: ElevatedButton.styleFrom(backgroundColor: kBiru), child: Text('SIMPAN USER', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
          SizedBox(height: 12),
          Text('Catatan: Setelah simpan, PJ akan diminta login ulang. Ini normal karena Firebase.', style: TextStyle(color: Colors.grey, fontSize: 12)),
        ]),
      ),
    );
  }
}