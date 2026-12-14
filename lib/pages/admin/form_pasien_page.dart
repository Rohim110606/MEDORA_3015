import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/pasien_provider.dart';
import '../../widgets/identity_footer.dart';
import '../../widgets/tampilan_list_grid.dart';

/// Form pendaftaran pasien baru — hanya dibuka dari halaman Admin.
class FormPasienPage extends StatefulWidget {
  const FormPasienPage({super.key});

  @override
  State<FormPasienPage> createState() => _FormPasienPageState();
}

class _FormPasienPageState extends State<FormPasienPage> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _nik = TextEditingController();
  final _alamat = TextEditingController();
  final _telepon = TextEditingController();
  final _alergi = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _passwordTerlihat = false;
  String _jenisKelamin = 'Laki-laki';
  String _golonganDarah = 'O';
  DateTime? _tanggalLahir;
  bool _menyimpan = false;

  @override
  void dispose() {
    _nama.dispose();
    _nik.dispose();
    _alamat.dispose();
    _telepon.dispose();
    _alergi.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _tanggalLahir = picked);
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_tanggalLahir == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tanggal lahir wajib dipilih')));
      return;
    }
    setState(() => _menyimpan = true);
    // Admin membuatkan akun login pasien dengan password sementara.
    final auth = context.read<AuthProvider>();
    final akunOk = await auth.daftarkanPasien(_nama.text.trim(),
        _email.text.trim(), _password.text, _telepon.text.trim());
    if (!mounted) return;
    if (!akunOk) {
      setState(() => _menyimpan = false);
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(auth.error ?? 'Gagal membuat akun pasien')));
      return;
    }
    final t = _tanggalLahir!;
    final tanggal =
        '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
    final pasien = await context.read<PasienProvider>().daftarkan(
          nama: _nama.text.trim(),
          nik: _nik.text.trim(),
          tanggalLahir: tanggal,
          jenisKelamin: _jenisKelamin,
          golonganDarah: _golonganDarah,
          alamat: _alamat.text.trim(),
          telepon: _telepon.text.trim(),
          alergi:
              _alergi.text.trim().isEmpty ? 'Tidak ada' : _alergi.text.trim(),
          email: _email.text.trim(),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            'Pasien ${pasien.nama} terdaftar dengan No. RM ${pasien.noRm}')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(title: const Text('Daftarkan Pasien Baru')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const KepalaBagian(
              icon: Icons.person_add,
              judul: 'Daftarkan Pasien Baru',
              keterangan: 'No. RM dibuat otomatis.',
            ),
            const SizedBox(height: 20),
            _field(_nama, 'Nama Lengkap', wajib: true),
            _field(_nik, 'NIK', wajib: true, keyboard: TextInputType.number),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tanggal Lahir'),
              subtitle: Text(_tanggalLahir == null
                  ? 'Belum dipilih'
                  : '${_tanggalLahir!.day}/${_tanggalLahir!.month}/${_tanggalLahir!.year}'),
              trailing: const Icon(Icons.calendar_month),
              onTap: _pilihTanggal,
            ),
            DropdownButtonFormField<String>(
              initialValue: _jenisKelamin,
              decoration: const InputDecoration(
                  labelText: 'Jenis Kelamin', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'Laki-laki', child: Text('Laki-laki')),
                DropdownMenuItem(value: 'Perempuan', child: Text('Perempuan')),
              ],
              onChanged: (v) =>
                  setState(() => _jenisKelamin = v ?? _jenisKelamin),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _golonganDarah,
              decoration: const InputDecoration(
                  labelText: 'Golongan Darah', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'A', child: Text('A')),
                DropdownMenuItem(value: 'B', child: Text('B')),
                DropdownMenuItem(value: 'AB', child: Text('AB')),
                DropdownMenuItem(value: 'O', child: Text('O')),
              ],
              onChanged: (v) =>
                  setState(() => _golonganDarah = v ?? _golonganDarah),
            ),
            const SizedBox(height: 12),
            _field(_alamat, 'Alamat', wajib: true),
            _field(_telepon, 'Nomor Telepon',
                wajib: true, keyboard: TextInputType.phone),
            _field(_alergi, 'Alergi (kosongkan bila tidak ada)'),
            _field(_email, 'Email Akun Pasien',
                wajib: true, keyboard: TextInputType.emailAddress),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextFormField(
                controller: _password,
                obscureText: !_passwordTerlihat,
                decoration: InputDecoration(
                  labelText: 'Password Sementara',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(_passwordTerlihat
                        ? Icons.visibility_off
                        : Icons.visibility),
                    onPressed: () =>
                        setState(() => _passwordTerlihat = !_passwordTerlihat),
                  ),
                ),
                validator: (v) => (v == null || v.length < 6)
                    ? 'Password sementara minimal 6 karakter'
                    : null,
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _menyimpan ? null : _simpan,
              icon: const Icon(Icons.person_add),
              label: Text(_menyimpan ? 'Menyimpan...' : 'Daftarkan Pasien'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label,
      {bool wajib = false, TextInputType? keyboard}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        keyboardType: keyboard,
        decoration: InputDecoration(
            labelText: label, border: const OutlineInputBorder()),
        validator: wajib
            ? (v) =>
                (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null
            : null,
      ),
    );
  }
}
