import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/akun_database.dart';
import '../../models/klinik.dart';
import '../../models/pasien.dart';
import '../../providers/klinik_provider.dart';
import '../../providers/pasien_provider.dart';
import '../../services/remed_service.dart';
import '../../widgets/identity_footer.dart';
import '../../widgets/tampilan_list_grid.dart';

/// Tambah konsultasi pasien oleh admin: tujuan pendaftaran
/// (poli, dokter, perawat, ruangan) dan waktu berlakunya
/// (tanggal + jam). Setiap konsultasi tersimpan sebagai data
/// baru; konsultasi lama pasien tidak tertimpa.
class FormKonsultasiPage extends StatefulWidget {
  const FormKonsultasiPage({super.key, required this.pasien});

  final Pasien pasien;

  @override
  State<FormKonsultasiPage> createState() => _FormKonsultasiPageState();
}

class _FormKonsultasiPageState extends State<FormKonsultasiPage> {
  final _formKey = GlobalKey<FormState>();
  final _keluhan = TextEditingController();
  String? _poli;
  String? _dokter;
  String? _perawat;
  String? _ruangan;
  DateTime? _tanggal;
  TimeOfDay? _jam;
  List<String> _namaDokter = [];
  List<String> _namaPerawat = [];
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _poli = widget.pasien.poli.isEmpty ? null : widget.pasien.poli;
    _dokter = widget.pasien.dokterPenanggung.isEmpty
        ? null
        : widget.pasien.dokterPenanggung;
    _perawat = widget.pasien.perawatPenanggung.isEmpty
        ? null
        : widget.pasien.perawatPenanggung;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<KlinikProvider>().muat();
      await _muatPengguna();
    });
  }

  /// Nama dokter/perawat dari akun lokal + API, agar konsultasi
  /// nyambung ke dashboard dokter/perawat yang dituju.
  Future<void> _muatPengguna() async {
    final service = context.read<RemedService>();
    final nama = <String, Set<String>>{'dokter': {}, 'perawat': {}};
    void tambah(String role, String n) {
      if (nama.containsKey(role) && n.trim().isNotEmpty) {
        nama[role]!.add(n.trim());
      }
    }

    try {
      for (final u in await AkunDatabase().tampilSemua()) {
        tambah(u.role, u.nama);
      }
    } catch (_) {}
    try {
      for (final d in await service.fetchDokter()) {
        tambah('dokter', d.nama);
      }
    } catch (_) {}
    try {
      for (final u in await service.fetchUsers()) {
        tambah(u.role, u.nama);
      }
    } catch (_) {}
    try {
      for (final u in await service.fetchPerawat()) {
        tambah('perawat', u.nama);
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _namaDokter = nama['dokter']!.toList()..sort();
      _namaPerawat = nama['perawat']!.toList()..sort();
      _perawat ??= _namaPerawat.isEmpty ? null : _namaPerawat.first;
      if (_dokter != null && !_namaDokter.contains(_dokter)) {
        _namaDokter = [_dokter!, ..._namaDokter];
      }
      if (_perawat != null && !_namaPerawat.contains(_perawat)) {
        _namaPerawat = [_perawat!, ..._namaPerawat];
      }
    });
  }

  @override
  void dispose() {
    _keluhan.dispose();
    super.dispose();
  }

  String get _tanggalTeks => _tanggal == null
      ? ''
      : '${_tanggal!.year.toString().padLeft(4, '0')}-'
          '${_tanggal!.month.toString().padLeft(2, '0')}-'
          '${_tanggal!.day.toString().padLeft(2, '0')}';

  String get _jamTeks => _jam == null
      ? ''
      : '${_jam!.hour.toString().padLeft(2, '0')}:'
          '${_jam!.minute.toString().padLeft(2, '0')}';

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate() || _menyimpan) return;
    if (_tanggal == null || _jam == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Tanggal dan jam konsultasi wajib dipilih')));
      return;
    }
    setState(() => _menyimpan = true);
    final pasien = widget.pasien;
    final konsultasi = Konsultasi(
      id: KlinikProvider.idBaru(),
      pasienId: pasien.id,
      namaPasien: pasien.nama,
      noRm: pasien.noRm,
      poli: _poli ?? '',
      namaDokter: _dokter ?? '',
      namaPerawat: _perawat ?? '',
      ruangan: _ruangan ?? '',
      tanggal: _tanggalTeks,
      jam: _jamTeks,
      keluhan: _keluhan.text.trim(),
      status: 'Menunggu',
      dibuatPada: DateTime.now().toIso8601String(),
    );
    await context.read<KlinikProvider>().tambahKonsultasi(konsultasi);
    if (!mounted) return;
    // Tujuan & jadwal terbaru juga jadi penanggung pasien saat ini.
    await context.read<PasienProvider>().simpanPerubahan(pasien.copyWith(
          poli: konsultasi.poli.isEmpty ? pasien.poli : konsultasi.poli,
          dokterPenanggung: konsultasi.namaDokter.isEmpty
              ? pasien.dokterPenanggung
              : konsultasi.namaDokter,
          perawatPenanggung: konsultasi.namaPerawat.isEmpty
              ? pasien.perawatPenanggung
              : konsultasi.namaPerawat,
          jadwalKontrol: '$_tanggalTeks $_jamTeks',
        ));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            'Konsultasi ${pasien.nama} $_tanggalTeks $_jamTeks tersimpan.')));
    Navigator.pop(context, true);
  }

  Widget _dropdown(String label, String? nilai, List<String> pilihan,
      ValueChanged<String?> onChanged,
      {bool wajib = false}) {
    final items = {...pilihan, if (nilai != null) nilai}.toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        initialValue: nilai,
        decoration: InputDecoration(
            labelText: label, border: const OutlineInputBorder()),
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
        validator: wajib
            ? (v) => (v == null || v.isEmpty) ? '$label wajib dipilih' : null
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final klinik = context.watch<KlinikProvider>();
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(title: const Text('Tambah Konsultasi')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            KepalaBagian(
              icon: Icons.event_note,
              judul: widget.pasien.nama,
              keterangan: 'No. RM ${widget.pasien.noRm}',
            ),
            const SizedBox(height: 20),
            const JudulBagian(judul: 'Tujuan Pendaftaran'),
            _dropdown(
                'Poli Tujuan',
                _poli,
                klinik.poli.map((e) => e.nama).toList(),
                (v) => setState(() => _poli = v),
                wajib: true),
            _dropdown('Dokter Tujuan', _dokter, _namaDokter,
                (v) => setState(() => _dokter = v),
                wajib: true),
            _dropdown('Perawat', _perawat, _namaPerawat,
                (v) => setState(() => _perawat = v)),
            _dropdown(
                'Ruangan',
                _ruangan,
                klinik.ruangan.map((e) => e.nama).toList(),
                (v) => setState(() => _ruangan = v)),
            const JudulBagian(judul: 'Waktu Konsultasi'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tanggal'),
              subtitle: Text(_tanggal == null ? 'Belum dipilih' : _tanggalTeks),
              trailing: const Icon(Icons.calendar_month),
              onTap: () async {
                final dipilih = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (dipilih != null) setState(() => _tanggal = dipilih);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Jam'),
              subtitle: Text(_jam == null ? 'Belum dipilih' : _jamTeks),
              trailing: const Icon(Icons.schedule),
              onTap: () async {
                final dipilih = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                if (dipilih != null) setState(() => _jam = dipilih);
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _keluhan,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: 'Keluhan / Tujuan Konsultasi',
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _menyimpan ? null : _simpan,
              icon: const Icon(Icons.save),
              label: const Text('Simpan Konsultasi'),
            ),
          ],
        ),
      ),
    );
  }
}
