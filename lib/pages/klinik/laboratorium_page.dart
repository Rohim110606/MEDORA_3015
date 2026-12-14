import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/klinik.dart';
import '../../models/pasien.dart';
import '../../providers/auth_provider.dart';
import '../../providers/klinik_provider.dart';
import '../../providers/pasien_provider.dart';
import '../../widgets/identity_footer.dart';
import '../../widgets/menu_peran.dart';
import '../../widgets/tampilan_list_grid.dart';

/// Laboratorium: dokter meminta pemeriksaan dan melihat hasilnya;
/// hasil diisi pada catatan yang sama; pasien melihat hasil miliknya.
class LaboratoriumPage extends StatefulWidget {
  const LaboratoriumPage({super.key, this.pasien});
  final Pasien? pasien;

  @override
  State<LaboratoriumPage> createState() => _LaboratoriumPageState();
}

class _LaboratoriumPageState extends State<LaboratoriumPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<KlinikProvider>().muat();
      context.read<PasienProvider>().muat();
    });
  }

  Future<Pasien?> _pilihPasien() async {
    if (widget.pasien != null) return widget.pasien;
    final user = context.read<AuthProvider>().user!;
    final klinik = context.read<KlinikProvider>();
    // Dokter hanya meminta lab untuk pasien yang ditujukan ke dia
    // atau pasien penanggungnya.
    final idSaya = klinik.idPasienDokter(user.nama, spesialisasi: user.spesialisasi);
    final items = context
        .read<PasienProvider>()
        .items
        .where((p) =>
            idSaya.contains(p.id) ||
            p.dokterPenanggung.trim().toLowerCase() ==
                user.nama.trim().toLowerCase())
        .toList();
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Belum ada pasien yang ditujukan ke Anda.')));
      return null;
    }
    return showDialog<Pasien>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Pilih Pasien'),
        children: [
          for (final p in items)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, p),
              child: Text('${p.nama} • ${p.noRm}'),
            ),
        ],
      ),
    );
  }

  Future<void> _minta() async {
    final pasien = await _pilihPasien();
    if (pasien == null || !mounted) return;
    final user = context.read<AuthProvider>().user!;
    final hasil = await dialogFormulir(context,
        judul: 'Minta Pemeriksaan Lab — ${pasien.nama}',
        field: ['Nama Pemeriksaan', 'Nilai Rujukan'],
        tombol: 'Kirim Permintaan');
    if (hasil == null || hasil['Nama Pemeriksaan']!.isEmpty || !mounted) {
      return;
    }
    final sekarang = DateTime.now();
    await context.read<KlinikProvider>().simpanLab(HasilLab(
          id: KlinikProvider.idBaru(),
          pasienId: pasien.id,
          namaPasien: pasien.nama,
          noRm: pasien.noRm,
          namaPemeriksaan: hasil['Nama Pemeriksaan']!,
          nilaiRujukan: hasil['Nilai Rujukan']!,
          tanggal:
              '${sekarang.year}-${sekarang.month.toString().padLeft(2, '0')}-${sekarang.day.toString().padLeft(2, '0')}',
          status: 'Diminta',
          dimintaOleh: user.nama,
        ));
    // Pasien menerima notifikasi pemeriksaan.
    if (!mounted) return;
    await context.read<KlinikProvider>().simpanNotifikasi(NotifikasiPasien(
          id: KlinikProvider.idBaru(),
          pasienId: pasien.id,
          judul: 'Pemeriksaan laboratorium diminta',
          isi: '${hasil['Nama Pemeriksaan']} diminta oleh ${user.nama}.',
          tanggal:
              '${sekarang.year}-${sekarang.month.toString().padLeft(2, '0')}-${sekarang.day.toString().padLeft(2, '0')}',
        ));
  }

  Future<void> _isiHasil(HasilLab item) async {
    final hasil = await dialogFormulir(context,
        judul: 'Hasil ${item.namaPemeriksaan}',
        field: [
          'Hasil',
          'Status (Diminta/Diproses/Selesai)'
        ],
        awal: {
          'Hasil': item.hasil,
          'Status (Diminta/Diproses/Selesai)': item.status
        });
    if (hasil == null || !mounted) return;
    await context.read<KlinikProvider>().simpanLab(item.copyWith(
          hasil: hasil['Hasil'],
          status: hasil['Status (Diminta/Diproses/Selesai)']!.isEmpty
              ? item.status
              : hasil['Status (Diminta/Diproses/Selesai)'],
        ));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    final klinik = context.watch<KlinikProvider>();
    // Ketat seperti konsultasi: perawat hanya lab pasien
    // tanggung jawabnya, dokter hanya lab pasien yang ditujukan
    // ke dia atau yang dia minta sendiri.
    final daftar = widget.pasien != null
        ? klinik.labPasien(widget.pasien!.id)
        : user.isPerawat
            ? klinik.labPasienIds(klinik.idPasienPerawat(user.nama, unit: user.unit))
            : user.isDokter
                ? klinik.lab
                    .where((e) =>
                        klinik.idPasienDokter(user.nama, spesialisasi: user.spesialisasi).contains(e.pasienId) ||
                        e.dimintaOleh.trim().toLowerCase() ==
                            user.nama.trim().toLowerCase())
                    .toList()
                : klinik.lab;
    final idPasienSaya = user.isPerawat
        ? klinik.idPasienPerawat(user.nama, unit: user.unit)
        : user.isDokter
            ? klinik.idPasienDokter(user.nama, spesialisasi: user.spesialisasi)
            : const <int>{};
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(
        title: const Text('Laboratorium'),
        actions: const [TombolListGrid()],
      ),
      floatingActionButton: user.isDokter
          ? FloatingActionButton.extended(
              onPressed: _minta,
              icon: const Icon(Icons.science),
              label: const Text('Minta Pemeriksaan'),
            )
          : null,
      body: klinik.loading
          ? const Center(child: CircularProgressIndicator())
          : daftar.isEmpty
              ? const KeadaanKosong(
                  icon: Icons.science_outlined,
                  judul: 'Belum ada pemeriksaan laboratorium',
                  keterangan: 'Tekan Minta Pemeriksaan.',
                )
              : DaftarListGrid(
                  padding: const EdgeInsets.all(12),
                  itemCount: daftar.length,
                  itemBuilder: (context, i) {
                    final item = daftar[i];
                    return KartuInfo(
                      icon: Icons.science,
                      judul: item.namaPemeriksaan,
                      subjudul: '${item.namaPasien} • ${item.tanggal}'
                          '${item.hasil.isEmpty ? '' : '\nHasil: ${item.hasil}'}'
                          '${item.nilaiRujukan.isEmpty ? '' : '\nRujukan: ${item.nilaiRujukan}'}'
                          '${item.dimintaOleh.isEmpty ? '' : '\nDiminta oleh: ${item.dimintaOleh}'}',
                      chip: item.status,
                      trailing: ((user.isDokter &&
                                  (idPasienSaya.contains(item.pasienId) ||
                                      item.dimintaOleh.trim().toLowerCase() ==
                                          user.nama.trim().toLowerCase())) ||
                              (user.isPerawat &&
                                  idPasienSaya.contains(item.pasienId)))
                          ? IconButton(
                              icon: const Icon(Icons.edit_note),
                              tooltip: 'Isi hasil',
                              onPressed: () => _isiHasil(item),
                            )
                          : null,
                    );
                  },
                ),
    );
  }
}
