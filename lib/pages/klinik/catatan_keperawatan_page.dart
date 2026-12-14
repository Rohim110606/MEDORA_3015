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

/// Catatan keperawatan: tanda vital, keluhan, dan tindakan
/// keperawatan.
/// Perawat menulis; dokter membaca hasil pemeriksaan perawat;
/// pasien membaca catatan miliknya.
class CatatanKeperawatanPage extends StatefulWidget {
  const CatatanKeperawatanPage({super.key, this.pasien});
  final Pasien? pasien;

  @override
  State<CatatanKeperawatanPage> createState() => _CatatanKeperawatanPageState();
}

class _CatatanKeperawatanPageState extends State<CatatanKeperawatanPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<KlinikProvider>().muat();
      context.read<PasienProvider>().muat();
    });
  }

  Future<void> _tambah() async {
    final pasienProvider = context.read<PasienProvider>();
    final user = context.read<AuthProvider>().user!;
    Pasien? dipilih = widget.pasien;
    if (dipilih == null) {
      if (pasienProvider.items.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Belum ada pasien terdaftar. Minta admin '
                'mendaftarkan pasien terlebih dahulu.')));
        return;
      }
      final klinik = context.read<KlinikProvider>();
      final idSaya = klinik
          .konsultasiPerawat(user.nama, unit: user.unit)
          .map((k) => k.pasienId)
          .toSet();
      final pasienSaya =
          pasienProvider.items.where((p) => idSaya.contains(p.id)).toList();
      if (pasienSaya.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Belum ada pasien yang ditujukan ke Anda.')));
        return;
      }
      dipilih = await showDialog<Pasien>(
        context: context,
        builder: (context) => SimpleDialog(
          title: const Text('Pilih Pasien'),
          children: [
            for (final p in pasienSaya)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, p),
                child: Text('${p.nama} • ${p.noRm}'),
              ),
          ],
        ),
      );
      if (dipilih == null || !mounted) return;
    }
    final pasien = dipilih;
    const field = [
      'Tekanan Darah',
      'Suhu Tubuh',
      'Denyut Jantung',
      'Saturasi Oksigen',
      'Keluhan Pasien',
      'Tindakan Keperawatan',
    ];
    final hasil = await dialogFormulir(context,
        judul: 'Catatan untuk ${pasien.nama}', field: field);
    if (hasil == null || !mounted) return;
    final sekarang = DateTime.now();
    final waktu =
        '${sekarang.year}-${sekarang.month.toString().padLeft(2, '0')}-${sekarang.day.toString().padLeft(2, '0')} '
        '${sekarang.hour.toString().padLeft(2, '0')}:${sekarang.minute.toString().padLeft(2, '0')}';
    await context.read<KlinikProvider>().simpanCatatan(CatatanKeperawatan(
          id: KlinikProvider.idBaru(),
          pasienId: pasien.id,
          namaPasien: pasien.nama,
          noRm: pasien.noRm,
          namaPerawat: user.nama,
          waktu: waktu,
          tekananDarah: hasil['Tekanan Darah']!,
          suhuTubuh: hasil['Suhu Tubuh']!,
          denyutJantung: hasil['Denyut Jantung']!,
          saturasiOksigen: hasil['Saturasi Oksigen']!,
          keluhan: hasil['Keluhan Pasien']!,
          tindakan: hasil['Tindakan Keperawatan']!,
          pemberianObat: '',
          perkembangan: '',
          instruksiDokter: '',
          laporanPerubahan: '',
        ));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    final klinik = context.watch<KlinikProvider>();
    // Ketat seperti konsultasi: perawat hanya melihat catatan
    // tulisannya sendiri, dokter hanya catatan pasien yang
    // ditujukan ke dia. Pasien hanya catatan miliknya.
    final daftar = widget.pasien != null
        ? klinik.catatanPasien(widget.pasien!.id)
        : user.isPerawat
            ? klinik.catatanPerawat(user.nama)
            : user.isDokter
                ? klinik.catatanPasienIds(klinik.idPasienDokter(user.nama, spesialisasi: user.spesialisasi))
                : klinik.catatan;
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(
        title: Text(widget.pasien == null
            ? 'Catatan Keperawatan'
            : 'Catatan ${widget.pasien!.nama}'),
        actions: const [TombolListGrid()],
      ),
      floatingActionButton: user.isPerawat
          ? FloatingActionButton.extended(
              onPressed: _tambah,
              icon: const Icon(Icons.note_add),
              label: const Text('Catat Kondisi'),
            )
          : null,
      body: klinik.loading
          ? const Center(child: CircularProgressIndicator())
          : daftar.isEmpty
              ? const KeadaanKosong(
                  icon: Icons.monitor_heart_outlined,
                  judul: 'Belum ada catatan keperawatan',
                  keterangan: 'Tekan Catat Kondisi.',
                )
              : DaftarListGrid(
                  padding: const EdgeInsets.all(12),
                  itemCount: daftar.length,
                  itemBuilder: (context, i) {
                    final c = daftar[i];
                    final baris = [
                      if (c.tandaVitalRingkas.isNotEmpty) c.tandaVitalRingkas,
                      if (c.keluhan.isNotEmpty) 'Keluhan: ${c.keluhan}',
                      if (c.tindakan.isNotEmpty) 'Tindakan: ${c.tindakan}',
                      if (c.pemberianObat.isNotEmpty)
                        'Pemberian obat: ${c.pemberianObat}',
                      if (c.perkembangan.isNotEmpty)
                        'Perkembangan: ${c.perkembangan}',
                      if (c.instruksiDokter.isNotEmpty)
                        'Instruksi dokter: ${c.instruksiDokter}',
                      if (c.laporanPerubahan.isNotEmpty)
                        'Laporan perubahan: ${c.laporanPerubahan}',
                    ].join('\n');
                    return KartuInfo(
                      icon: Icons.monitor_heart,
                      judul: c.namaPasien,
                      subjudul: 'No. RM ${c.noRm} • ${c.waktu}\n'
                          'Perawat: ${c.namaPerawat}'
                          '${baris.isEmpty ? '' : '\n$baris'}',
                      chip: 'Tanda vital & tindakan',
                      trailing: user.isPerawat &&
                              c.namaPerawat.trim().toLowerCase() ==
                                  user.nama.trim().toLowerCase()
                          ? IconButton(
                              icon: const Icon(Icons.delete_outline),
                              tooltip: 'Hapus catatan',
                              onPressed: () async {
                                final yakin = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Hapus catatan?'),
                                    content: const Text(
                                        'Catatan ini hilang dari perawat, dokter, dan pasien.'),
                                    actions: [
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text('Batal')),
                                      FilledButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          child: const Text('Hapus')),
                                    ],
                                  ),
                                );
                                if (yakin == true && context.mounted) {
                                  await context
                                      .read<KlinikProvider>()
                                      .hapusCatatan(c.id);
                                }
                              },
                            )
                          : null,
                    );
                  },
                ),
    );
  }
}
