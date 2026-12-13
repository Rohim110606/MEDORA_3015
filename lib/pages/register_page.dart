import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/pasien_provider.dart';
import '../widgets/identity_footer.dart';

/// Halaman registrasi akun pasien (W1 halaman daftar, W7 Firebase
/// Authentication). Akun dokter, perawat, apoteker, dan admin tidak
/// dapat didaftarkan di sini: hanya admin yang membuatkannya, agar
/// orang luar tidak mengaku tenaga medis. Setelah pasien mendaftar,
/// admin melengkapi data pasien dan No. RM dengan email yang sama.
/// Tampilannya mengikuti halaman login: logo, judul, kolom bergaris
/// bawah dengan ikon, tombol Daftar, dan identitas di footnote.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _passwordTerlihat = false;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _daftar() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      _nama.text.trim(),
      _email.text.trim(),
      _password.text,
      role: 'pasien',
    );
    if (!mounted) return;
    if (ok) {
      // Data pasiennya langsung dibuat dan dihubungkan ke akun ini
      // lewat email, agar tampil di admin/dokter/perawat dan
      // dashboard pasien dengan No. RM yang sama.
      await context
          .read<PasienProvider>()
          .daftarkanMandiri(_nama.text.trim(), _email.text.trim());
      if (!mounted) return;
      // Kembali ke halaman login; pasien harus login terlebih dahulu,
      // tidak langsung masuk ke dashboard.
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? 'Registrasi gagal')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthProvider>().loading;
    final warna = Theme.of(context).colorScheme.primary;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          Expanded(
            child: Padding(
              // Form bergeser ke atas keyboard, footnote tetap di bawah
              // (tertutup keyboard) dan tidak ikut naik.
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset('assets/images/logo.png',
                            width: 110, height: 110),
                        const SizedBox(height: 16),
                        Text(
                          'Daftar Akun Pasien',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        const Text('MEDORA — Riwayat Rekam Medis'),
                        const SizedBox(height: 36),
                        TextFormField(
                          controller: _nama,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Nama Lengkap',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Nama wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.mail_outline),
                          ),
                          validator: (v) => (v == null || !v.contains('@'))
                              ? 'Email tidak valid'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _password,
                          obscureText: !_passwordTerlihat,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(_passwordTerlihat
                                  ? Icons.visibility_off
                                  : Icons.visibility),
                              onPressed: () => setState(
                                  () => _passwordTerlihat = !_passwordTerlihat),
                            ),
                          ),
                          validator: (v) => (v == null || v.length < 6)
                              ? 'Password minimal 6 karakter'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        const Text('Khusus pasien.',
                            textAlign: TextAlign.center),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: FilledButton(
                            onPressed: loading ? null : _daftar,
                            child: Text(loading ? 'Memproses...' : 'Daftar'),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed:
                              loading ? null : () => Navigator.pop(context),
                          child: Text(
                            'Sudah punya akun? Masuk',
                            style: TextStyle(
                                color: warna, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const IdentityFooter(),
        ],
      ),
    );
  }
}
