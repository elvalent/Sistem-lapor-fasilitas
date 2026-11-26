import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme.dart';
import '../helpers.dart';
import 'register_page.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    String email = _email.text.trim();
    String pass = _pass.text.trim();
    if (email.isEmpty || pass.isEmpty) {
      showMsg(context, 'Email & Password wajib diisi', color: Colors.orange);
      return;
    }
    setState(() => _loading = true);
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: pass);
      final uid = cred.user!.uid;
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (!userDoc.exists) {
        await FirebaseAuth.instance.signOut();
        throw 'Akun belum punya role. Hubungi admin.';
      }
      final data = userDoc.data()!;
      final role = data['role'] ?? 'Mahasiswa';
      final nama = data['nama'] ?? email;
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(role: role, nama: nama)));
    } on FirebaseAuthException catch (e) {
      String msg = 'Login gagal';
      if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') msg = 'Email / Password salah';
      if (e.code == 'invalid-email') msg = 'Format email salah';
      if (e.code == 'too-many-requests') msg = 'Terlalu banyak percobaan, coba lagi nanti';
      if (mounted) showMsg(context, msg, color: Colors.red);
    } catch (e) {
      if (mounted) showMsg(context, '$e', color: Colors.red);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _dec(String label, String hint, IconData icon, {Widget? suffix}) => InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: kBiru),
        suffixIcon: suffix,
        filled: true,
        fillColor: Color(0xFFF7F9FC),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(height: 30),
            Container(width: 64, height: 64, decoration: BoxDecoration(color: kBiru, borderRadius: BorderRadius.circular(16)), child: Icon(Icons.report_problem, color: Colors.white, size: 34)),
            SizedBox(height: 20),
            Text('Selamat Datang', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: kBiruTua)),
            Text('LaporFas UNPAM', style: TextStyle(fontSize: 15, color: Colors.grey)),
            SizedBox(height: 30),
            TextField(controller: _email, keyboardType: TextInputType.emailAddress, textInputAction: TextInputAction.next, decoration: _dec('Email', 'mhs@unpam.ac.id', Icons.email_outlined)),
            SizedBox(height: 14),
            TextField(
                controller: _pass,
                obscureText: _obscure,
                onSubmitted: (_) => _login(),
                decoration: _dec('Password', '123456', Icons.lock_outline,
                    suffix: IconButton(icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _obscure = !_obscure)))),
            SizedBox(height: 24),
            SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                    onPressed: _loading ? null : _login,
                    style: ElevatedButton.styleFrom(backgroundColor: kBiru, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: _loading ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : Text('MASUK', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
            SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RegisterPage())),
                child: Text('Belum punya akun? Daftar di sini', style: TextStyle(color: kBiru, fontWeight: FontWeight.bold)),
              ),
            ),
            Center(child: Text('Demo:\nmhs@unpam.ac.id / pj@unpam.ac.id\nPass: 123456', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 12))),
          ]),
        ),
      ),
    );
  }
}