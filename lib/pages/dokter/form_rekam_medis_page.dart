import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pasien.dart';
import '../../models/rekam_medis.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tersimpan_provider.dart';
import '../../widgets/identity_footer.dart';
import '../../widgets/tampilan_list_grid.dart';

/// Form pemeriksaan dokter: hasil pemeriksaan, diagnosis, rencana
/// pengobatan, resep, catatan konsultasi, permintaan laboratorium,
/// dan tindak lanjut. Perubahan diagnosis dicatat sebagai koreksi.
/// Admin dan perawat tidak membuat diagnosis/resep. Hasil tersimpan
/// di SQLite perangkat ini karena API GitHub bersifat statis (GET).
class FormRekamMedisPage extends StatefulWidget {
  const FormRekamMedisPage({
    super.key,
    required this.pasien,
    this.existing,
    this.konsultasiId,
    this.keluhanAwal = '',
  });

  final Pasien pasien;

  /// Konsultasi yang sedang dilayani; statusnya jadi Selesai
  /// setelah pemeriksaan ini tersimpan.
  final int? konsultasiId;
  final String keluhanAwal;

  /// Bila diisi, form berada dalam mode edit rekam medis ini.
  final RekamMedis? existing;

  @override
  State<FormRekamMedisPage> createState() => _FormRekamMedisPageState();
}

class _FormRekamMedisPageState extends State<FormRekamMedisPage> {
  final _formKey = GlobalKey<FormState>();
  late final _keluhan = TextEditingController(
      text: widget.existing?.keluhan ?? widget.keluhanAwal);
  late final _diagnosa =
      TextEditingController(text: widget.existing?.diagnosa ?? '');
  late final _tindakan =
      TextEditingController(text: widget.existing?.tindakan ?? '');
  late final _obat = TextEditingController(
      text: widget.existing?.resep.isNotEmpty == true
          ? widget.existing!.resep.first.namaObat
          : '');
  late final _aturanObat = TextEditingController(
      text: widget.existing?.resep.isNotEmpty == true
          ? widget.existing!.resep.first.aturan
          : '');
  late final _catatan =
      TextEditingController(text: widget.existing?.catatanDokter ?? '');
  late final _dosis = TextEditingController(
      text: widget.existing?.resep.isNotEmpty == true
          ? widget.existing!.resep.first.dosis
          : '');
  late final _jumlah = TextEditingController(
      text: widget.existing?.resep.isNotEmpty == true
          ? widget.existing!.resep.first.jumlah
          : '');
  late final _rencana =
      TextEditingController(text: widget.existing?.rencanaPengobatan ?? '');
  late final _konsultasi =
      TextEditingController(text: widget.existing?.catatanKonsultasi ?? '');
  late final _permintaanLab =
      TextEditingController(text: widget.existing?.permintaanLab ?? '');
  late final _hasilLab =
      TextEditingController(text: widget.existing?.hasilLab ?? '');
  late final _tindakLanjut =
      TextEditingController(text: widget.existing?.tindakLanjut ?? '');
  late final _poli = TextEditingController(
      text: widget.existing?.poli.isNotEmpty == true
          ? widget.existing!.poli
          : widget.pasien.poli);
  late final _ruangan =
      TextEditingController(text: widget.existing?.ruangan ?? '');
  bool _menyimpan = false;

  @override
  void dispose() {
    for (final c in [
      _keluhan,
      _diagnosa,
      _tindakan,
      _obat,
      _aturanObat,
      _catatan,
      _dosis,
      _jumlah,
      _rencana,
      _konsultasi,
      _permintaanLab,
      _hasilLab,
      _tindakLanjut,
      _poli,
      _ruangan,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate() || _menyimpan) return;
    setState(() => _menyimpan = true);
    final penulis = context.read<AuthProvider>().user!;
    final sekarang = DateTime.now();
    final tanggal = '${sekarang.year.toString().padLeft(4, '0')}-'
        '${sekarang.month.toString().padLeft(2, '0')}-'
        '${sekarang.day.toString().padLeft(2, '0')}';
    final lama = widget.existing;
    // Koreksi diagnosis tercatat: diagnosis lama tidak hilang.
    final koreksi = [...(lama?.koreksiDiagnosis ?? const <String>[])];
    if (lama != null &&
        lama.diagnosa.isNotEmpty &&
        lama.diagnosa != _diagnosa.text.trim()) {
      koreksi.add(
          '$tanggal: diagnosis dikoreksi dari "${lama.diagnosa}" menjadi "${_diagnosa.text.trim()}" oleh ${penulis.nama}');
    }
    final item = RekamMedis(
      // Edit mempertahankan id lama; baru memakai id negatif unik.
      id: lama?.id ?? -sekarang.millisecondsSinceEpoch,
      pasienId: widget.pasien.id,
      dokterId: lama?.dokterId ?? penulis.id,
      namaPasien: widget.pasien.nama,
      namaDokter:
          penulis.isDokter ? penulis.nama : (lama?.namaDokter ?? penulis.nama),
      tanggalKunjungan: lama?.tanggalKunjungan ?? tanggal,
      keluhan: _keluhan.text.trim(),
      diagnosa: _diagnosa.text.trim(),
      penyakit: lama?.penyakit ?? Penyakit(nama: _diagnosa.text.trim()),
      tindakan: _tindakan.text.trim(),
      resep: _obat.text.trim().isEmpty
          ? const []
          : [
              ResepObat(
                namaObat: _obat.text.trim(),
                dosis: _dosis.text.trim(),
                aturan: _aturanObat.text.trim(),
                jumlah: _jumlah.text.trim(),
              ),
            ],
      catatanDokter: _catatan.text.trim(),
      noRm: widget.pasien.noRm,
      statusResep: lama?.statusResep ?? 'Menunggu Verifikasi',
      spesialisasiDokter: penulis.isDokter
          ? penulis.spesialisasi
          : (lama?.spesialisasiDokter ?? ''),
      kodeIcd10: lama?.kodeIcd10 ?? '',
      tandaVital: lama?.tandaVital ?? const {},
      status: lama?.status ?? 'Selesai',
      poli: _poli.text.trim(),
      ruangan: _ruangan.text.trim(),
      rencanaPengobatan: _rencana.text.trim(),
      catatanKonsultasi: _konsultasi.text.trim(),
      permintaanLab: _permintaanLab.text.trim(),
      hasilLab: _hasilLab.text.trim(),
      tindakLanjut: _tindakLanjut.text.trim(),
      koreksiDiagnosis: koreksi,
      verifikasiResep: lama?.verifikasiResep ?? '',
      catatanVerifikasi: lama?.catatanVerifikasi ?? '',
      penyerahanObat: lama?.penyerahanObat ?? '',
    );
    await context.read<TersimpanProvider>().tambah(item);
    if (!mounted) return;
    // Status pengerjaan pasien hanya diubah perawat,
    // dokter hanya mencatat pemeriksaan.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Rekam medis ${widget.pasien.nama} tersimpan '
          '(${item.diagnosa}, $tanggal).',
        ),
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(
          title: Text(widget.existing == null
              ? 'Catat Pemeriksaan'
              : 'Edit Pemeriksaan / Koreksi Diagnosis')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const KepalaBagian(
              icon: Icons.note_add,
              judul: 'Catat Pemeriksaan',
              keterangan: 'Keluhan, diagnosis, tindakan, resep.',
            ),
            const SizedBox(height: 20),
            Card(
              child: ListTile(
                leading: const Icon(Icons.person),
                title: Text(widget.pasien.nama),
                subtitle: Text(
                  '${widget.pasien.noRm} • Gol. darah '
                  '${widget.pasien.golonganDarah}',
                ),
              ),
            ),
            const SizedBox(height: 16),
            _field(_poli, 'Poli', wajib: false),
            _field(_ruangan, 'Ruangan', wajib: false),
            _field(_keluhan, 'Keluhan'),
            _field(_diagnosa, 'Diagnosis / Nama Penyakit'),
            _field(_tindakan, 'Hasil Pemeriksaan & Tindakan'),
            _field(_rencana, 'Rencana Pengobatan', wajib: false),
            _field(_obat, 'Resep Obat (boleh kosong)', wajib: false),
            _field(_dosis, 'Dosis (boleh kosong)', wajib: false),
            _field(_aturanObat, 'Aturan Pakai Obat (boleh kosong)',
                wajib: false),
            _field(_jumlah, 'Jumlah Obat (boleh kosong)', wajib: false),
            _field(_konsultasi, 'Catatan Konsultasi', wajib: false),
            _field(_permintaanLab, 'Permintaan Laboratorium (boleh kosong)',
                wajib: false),
            _field(_hasilLab, 'Hasil Laboratorium (boleh kosong)',
                wajib: false),
            _field(_tindakLanjut, 'Tindak Lanjut Pasien', wajib: false),
            _field(_catatan, 'Catatan Dokter'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _menyimpan ? null : _simpan,
              child: Text(_menyimpan ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, {bool wajib = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: wajib
            ? (v) =>
                (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null
            : null,
      ),
    );
  }
}
