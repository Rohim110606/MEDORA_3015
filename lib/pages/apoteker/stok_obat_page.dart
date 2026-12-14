import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/klinik.dart';
import '../../providers/klinik_provider.dart';
import '../../widgets/identity_footer.dart';
import '../../widgets/menu_peran.dart';
import '../../widgets/tampilan_list_grid.dart';

/// Manajemen persediaan obat oleh apoteker: tambah data obat,
/// perbarui stok, catat obat masuk/keluar, pantau kedaluwarsa,
/// peringatan stok menipis, catat obat kedaluwarsa/tidak layak.
class StokObatPage extends StatefulWidget {
  const StokObatPage({super.key});

  @override
  State<StokObatPage> createState() => _StokObatPageState();
}

class _StokObatPageState extends State<StokObatPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => context.read<KlinikProvider>().muat());
  }

  Future<void> _form({Obat? existing}) async {
    const field = [
      'Nama Obat',
      'Satuan',
      'Stok',
      'Stok Minimum',
      'Tanggal Kedaluwarsa (YYYY-MM-DD)',
      'Keterangan',
    ];
    final hasil = await dialogFormulir(context,
        judul: existing == null ? 'Tambah Data Obat' : 'Ubah Data Obat',
        field: field,
        awal: existing == null
            ? const {}
            : {
                'Nama Obat': existing.nama,
                'Satuan': existing.satuan,
                'Stok': '${existing.stok}',
                'Stok Minimum': '${existing.stokMinimum}',
                'Tanggal Kedaluwarsa (YYYY-MM-DD)': existing.tanggalKedaluwarsa,
                'Keterangan': existing.keterangan,
              });
    if (hasil == null || hasil['Nama Obat']!.isEmpty || !mounted) return;
    await context.read<KlinikProvider>().simpanObat(Obat(
          id: existing?.id ?? KlinikProvider.idBaru(),
          nama: hasil['Nama Obat']!,
          satuan: hasil['Satuan']!.isEmpty ? 'tablet' : hasil['Satuan']!,
          stok: int.tryParse(hasil['Stok']!) ?? 0,
          stokMinimum: int.tryParse(hasil['Stok Minimum']!) ?? 10,
          tanggalKedaluwarsa: hasil['Tanggal Kedaluwarsa (YYYY-MM-DD)']!,
          keterangan: hasil['Keterangan']!,
        ));
  }

  Future<void> _mutasi(Obat item, bool masuk) async {
    final hasil = await dialogFormulir(context,
        judul:
            masuk ? 'Obat Masuk — ${item.nama}' : 'Obat Keluar — ${item.nama}',
        field: ['Jumlah'],
        tombol: masuk ? 'Catat Masuk' : 'Catat Keluar');
    if (hasil == null || !mounted) return;
    final jumlah = int.tryParse(hasil['Jumlah']!) ?? 0;
    if (jumlah <= 0) return;
    await context
        .read<KlinikProvider>()
        .ubahStok(item, masuk ? jumlah : -jumlah);
  }

  @override
  Widget build(BuildContext context) {
    final klinik = context.watch<KlinikProvider>();
    final menipis = klinik.obat.where((e) => e.stokMenipis).length;
    final kedaluwarsa = klinik.obat.where((e) => e.kedaluwarsa).length;
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(
        title: const Text('Persediaan Obat'),
        actions: const [TombolListGrid()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(),
        icon: const Icon(Icons.add),
        label: const Text('Data Obat'),
      ),
      body: klinik.loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (menipis > 0 || kedaluwarsa > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    child: Card(
                      margin: EdgeInsets.zero,
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: ListTile(
                        leading: const Icon(Icons.warning_amber),
                        title: Text('Peringatan: $menipis obat stok menipis, '
                            '$kedaluwarsa obat kedaluwarsa/tidak layak.'),
                      ),
                    ),
                  ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: JudulBagian(
                    judul: 'Daftar Persediaan Obat',
                  ),
                ),
                Expanded(
                  child: klinik.obat.isEmpty
                      ? const KeadaanKosong(
                          icon: Icons.medication_outlined,
                          judul: 'Belum ada data obat',
                          keterangan: 'Tekan Data Obat.',
                        )
                      : DaftarListGrid(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
                          itemCount: klinik.obat.length,
                          itemBuilder: (context, i) {
                            final item = klinik.obat[i];
                            return KartuInfo(
                              icon: Icons.medication_liquid,
                              judul: item.nama,
                              subjudul: 'Stok ${item.stok} ${item.satuan} '
                                  '(minimum ${item.stokMinimum})'
                                  '${item.tanggalKedaluwarsa.isEmpty ? '' : '\nKedaluwarsa: ${item.tanggalKedaluwarsa}'}'
                                  '${item.keterangan.isEmpty ? '' : '\n${item.keterangan}'}',
                              chip: item.kedaluwarsa
                                  ? 'Kedaluwarsa / tidak layak'
                                  : item.stokMenipis
                                      ? 'Stok menipis'
                                      : 'Stok aman',
                              trailing: PopupMenuButton<String>(
                                onSelected: (v) {
                                  if (v == 'masuk') _mutasi(item, true);
                                  if (v == 'keluar') _mutasi(item, false);
                                  if (v == 'ubah') _form(existing: item);
                                  if (v == 'hapus') {
                                    context
                                        .read<KlinikProvider>()
                                        .hapusObat(item.id);
                                  }
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                      value: 'masuk',
                                      child: Text('Catat Obat Masuk')),
                                  PopupMenuItem(
                                      value: 'keluar',
                                      child: Text('Catat Obat Keluar')),
                                  PopupMenuItem(
                                      value: 'ubah',
                                      child: Text('Ubah Data Obat')),
                                  PopupMenuItem(
                                      value: 'hapus',
                                      child: Text('Hapus Data Obat')),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
