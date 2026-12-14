import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/rekam_medis.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tersimpan_provider.dart';
import '../../widgets/identity_footer.dart';
import '../../widgets/tampilan_list_grid.dart';

/// Dokter hanya mengedit kolom resep obat pada rekam medis.
/// Resep yang disimpan langsung terhubung ke admin apoteker:
/// muncul di halaman apoteker berdasarkan nomor rekam medis
/// dengan status awal "Menunggu Verifikasi".
class FormResepPage extends StatefulWidget {
  const FormResepPage({super.key, required this.rekamMedis});

  final RekamMedis rekamMedis;

  @override
  State<FormResepPage> createState() => _FormResepPageState();
}

class _FormResepPageState extends State<FormResepPage> {
  final _formKey = GlobalKey<FormState>();
  late final List<TextEditingController> _obat;
  late final List<TextEditingController> _dosis;
  late final List<TextEditingController> _aturan;
  late final List<TextEditingController> _jumlah;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    final awal = widget.rekamMedis.resep.isEmpty
        ? [const ResepObat(namaObat: '')]
        : widget.rekamMedis.resep;
    _obat = awal.map((r) => TextEditingController(text: r.namaObat)).toList();
    _dosis = awal.map((r) => TextEditingController(text: r.dosis)).toList();
    _aturan = awal.map((r) => TextEditingController(text: r.aturan)).toList();
    _jumlah = awal.map((r) => TextEditingController(text: r.jumlah)).toList();
  }

  @override
  void dispose() {
    for (final list in [_obat, _dosis, _aturan, _jumlah]) {
      for (final c in list) {
        c.dispose();
      }
    }
    super.dispose();
  }

  void _tambahBaris() {
    setState(() {
      _obat.add(TextEditingController());
      _dosis.add(TextEditingController());
      _aturan.add(TextEditingController());
      _jumlah.add(TextEditingController());
    });
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate() || _menyimpan) return;
    setState(() => _menyimpan = true);
    final dokter = context.read<AuthProvider>().user!;
    final resep = <ResepObat>[];
    for (var i = 0; i < _obat.length; i++) {
      if (_obat[i].text.trim().isEmpty) continue;
      resep.add(ResepObat(
        namaObat: _obat[i].text.trim(),
        dosis: _dosis[i].text.trim(),
        aturan: _aturan[i].text.trim(),
        jumlah: _jumlah[i].text.trim(),
      ));
    }
    final hasil = widget.rekamMedis.copyWith(
      resep: resep,
      statusResep: 'Menunggu Verifikasi',
      verifikasiResep: '',
      catatanVerifikasi: '',
      namaDokter: dokter.nama,
      spesialisasiDokter:
          dokter.spesialisasi.isNotEmpty ? dokter.spesialisasi : null,
    );
    await context.read<TersimpanProvider>().tambah(hasil);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
            'Resep tersimpan dan terkirim ke apoteker (status: Menunggu Verifikasi)')));
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final rm = widget.rekamMedis;
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(title: const Text('Edit Resep Obat')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const KepalaBagian(
              icon: Icons.medication,
              judul: 'Edit Resep Obat',
              keterangan: 'Obat, dosis, aturan pakai.',
            ),
            const SizedBox(height: 20),
            Card(
              child: ListTile(
                leading: const Icon(Icons.assignment),
                title: Text('${rm.namaPasien} • ${rm.noRm}'),
                subtitle: Text(
                    'No. Riwayat ${rm.id} • ${rm.diagnosa} • ${rm.tanggalKunjungan}'),
              ),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < _obat.length; i++) ...[
              Text('Obat ${i + 1}',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              _field(_obat[i], 'Nama Obat', wajib: i == 0),
              _field(_dosis[i], 'Dosis (mis. 2x1)'),
              _field(_aturan[i], 'Aturan Pakai (mis. sesudah makan)'),
              _field(_jumlah[i], 'Jumlah (mis. 30 tablet)'),
              const SizedBox(height: 8),
            ],
            OutlinedButton.icon(
              onPressed: _tambahBaris,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Obat'),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _menyimpan ? null : _simpan,
              icon: const Icon(Icons.send),
              label: Text(
                  _menyimpan ? 'Mengirim...' : 'Simpan & Kirim ke Apoteker'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, {bool wajib = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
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
