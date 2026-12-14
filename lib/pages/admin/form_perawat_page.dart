import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/identity_footer.dart';
import '../../widgets/tampilan_list_grid.dart';

/// Admin mendaftarkan akun perawat per unit tugas. Perawat tidak
/// dapat mendaftar sendiri, sama seperti dokter.
class FormPerawatPage extends StatefulWidget {
  const FormPerawatPage({super.key});

  @override
  State<FormPerawatPage> createState() => _FormPerawatPageState();
}

class _FormPerawatPageState extends State<FormPerawatPage> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String _unit = 'Poli Umum';

  static const _daftarUnit = [
    'Poli Umum',
    'Poli Penyakit Dalam',
    'Poli Anak',
    'Poli Jantung',
    'Poli Bedah',
    'Poli Kandungan',
    'Ruang Rawat A',
    'Ruang Rawat B',
    'IGD',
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
    final ok = await auth.daftarkanPerawat(
        _nama.text.trim(), _email.text.trim(), _password.text, _unit);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok
            ? 'Perawat ${_nama.text.trim()} terdaftar.'
            : auth.error ?? 'Pendaftaran perawat gagal')));
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthProvider>().loading;
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(title: const Text('Daftarkan Perawat')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const KepalaBagian(
              icon: Icons.health_and_safety,
              judul: 'Daftarkan Perawat',
              keterangan: 'Akun perawat per unit tugas.',
            ),
            const SizedBox(height: 20),
            _field(_nama, 'Nama Lengkap Perawat',
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Nama wajib diisi'
                    : null),
            _field(_email, 'Email Perawat',
                validator: (v) => (v == null || !v.contains('@'))
                    ? 'Email tidak valid'
                    : null),
            DropdownButtonFormField<String>(
              initialValue: _unit,
              decoration: const InputDecoration(
                  labelText: 'Unit Tugas', border: OutlineInputBorder()),
              items: _daftarUnit
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _unit = v ?? _unit),
            ),
            const SizedBox(height: 12),
            _field(_password, 'Password Sementara',
                obscure: true,
                validator: (v) => (v == null || v.length < 6)
                    ? 'Password minimal 6 karakter'
                    : null),
            FilledButton(
              onPressed: loading ? null : _simpan,
              child: Text(loading ? 'Memproses...' : 'Daftarkan Perawat'),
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
