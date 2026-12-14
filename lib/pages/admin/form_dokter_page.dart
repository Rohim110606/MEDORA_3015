import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/identity_footer.dart';
import '../../widgets/tampilan_list_grid.dart';

/// Admin mendaftarkan akun dokter (per spesialisasi).
///
/// Dokter tidak dapat mendaftar sendiri dari halaman Daftar, agar
/// orang luar tidak dapat mengaku dokter dan mengakses rekam medis
/// pasien. Admin yang membuatkan akunnya, dokter tinggal login.
class FormDokterPage extends StatefulWidget {
  const FormDokterPage({super.key});

  @override
  State<FormDokterPage> createState() => _FormDokterPageState();
}

class _FormDokterPageState extends State<FormDokterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String _spesialisasi = 'Penyakit Dalam';

  static const _daftarSpesialisasi = [
    'Umum',
    'Penyakit Dalam',
    'Jantung dan Pembuluh Darah',
    'Anak',
    'Bedah',
    'Kandungan dan Kebidanan',
    'Saraf',
    'Mata',
    'THT',
    'Kulit dan Kelamin',
  ];

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.daftarkanDokter(
      _nama.text.trim(),
      _email.text.trim(),
      _password.text,
      _spesialisasi,
    );
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Dokter ${_nama.text.trim()} terdaftar.'),
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? 'Pendaftaran dokter gagal')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthProvider>().loading;
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(title: const Text('Daftarkan Dokter')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const KepalaBagian(
              icon: Icons.medical_services,
              judul: 'Daftarkan Dokter',
              keterangan: 'Akun dokter per spesialisasi.',
            ),
            const SizedBox(height: 20),
            _field(_nama, 'Nama Lengkap Dokter',
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Nama wajib diisi'
                    : null),
            _field(_email, 'Email Dokter',
                validator: (v) => (v == null || !v.contains('@'))
                    ? 'Email tidak valid'
                    : null),
            DropdownButtonFormField<String>(
              initialValue: _spesialisasi,
              decoration: const InputDecoration(
                  labelText: 'Spesialisasi Dokter',
                  border: OutlineInputBorder()),
              items: _daftarSpesialisasi
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) =>
                  setState(() => _spesialisasi = v ?? _spesialisasi),
            ),
            const SizedBox(height: 12),
            _field(_password, 'Password Sementara',
                obscure: true,
                validator: (v) => (v == null || v.length < 6)
                    ? 'Password minimal 6 karakter'
                    : null),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: loading ? null : _simpan,
              child: Text(loading ? 'Memproses...' : 'Daftarkan Dokter'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label,
      {bool obscure = false, String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        obscureText: obscure,
        decoration: InputDecoration(
            labelText: label, border: const OutlineInputBorder()),
        validator: validator,
      ),
    );
  }
}
