import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/gabung_rekam_medis.dart';
import '../../models/rekam_medis.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tersimpan_provider.dart';
import '../../services/remed_service.dart';
import '../../widgets/error_view.dart';
import '../detail_rekam_medis_page.dart';
import '../settings_page.dart';
import '../../providers/klinik_provider.dart';
import '../../widgets/menu_peran.dart';
import '../../widgets/tampilan_list_grid.dart';
import 'stok_obat_page.dart';
import '../../widgets/identity_footer.dart';

/// Dashboard apoteker: resep masuk dari dokter, menunggu
/// verifikasi, diproses, sudah diserahkan, informasi stok obat,
/// verifikasi resep, persediaan, penyerahan, dan riwayat obat.
class ApotekerHomePage extends StatefulWidget {
  const ApotekerHomePage({super.key});

  @override
  State<ApotekerHomePage> createState() => _ApotekerHomePageState();
}

class _ApotekerHomePageState extends State<ApotekerHomePage> {
  Future<List<RekamMedis>>? _dariApi;
  String _filterStatus = 'Semua';
  String _kataKunci = '';

  @override
  void initState() {
    super.initState();
    _dariApi = context.read<RemedService>().fetchRekamMedis();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TersimpanProvider>().muat();
      context.read<KlinikProvider>().muat();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    final lokal = context.watch<TersimpanProvider>().items;
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(
        title: const Text('MEDORA Apoteker'),
        actions: [
          const TombolListGrid(),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SettingsPage())),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: FutureBuilder<List<RekamMedis>>(
        future: _dariApi,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              lokal.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError && lokal.isEmpty) {
            return ErrorView(
              message: snapshot.error.toString(),
              onRetry: () => setState(() =>
                  _dariApi = context.read<RemedService>().fetchRekamMedis()),
            );
          }
          final semua = gabungRekamMedis(snapshot.data ?? [], lokal)
              .where((e) => e.resep.isNotEmpty)
              .where((e) =>
                  _filterStatus == 'Semua' || e.statusResep == _filterStatus)
              .where((e) {
            final q = _kataKunci.toLowerCase();
            return q.isEmpty ||
                e.noRm.toLowerCase().contains(q) ||
                e.id.toString().contains(q) ||
                e.namaPasien.toLowerCase().contains(q);
          }).toList();

          final klinik = context.watch<KlinikProvider>();
          return RefreshIndicator(
            onRefresh: () async {
              setState(() =>
                  _dariApi = context.read<RemedService>().fetchRekamMedis());
              await context.read<TersimpanProvider>().muat();
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                KepalaBagian(
                  icon: Icons.medication,
                  judul: 'Halo, ${user.namaTampil}',
                  keterangan: 'Apoteker • Resep dan stok obat',
                ),
                const JudulBagian(
                  judul: 'Menu Utama Apoteker',
                ),
                MenuPeran(
                  icon: Icons.inventory_2,
                  judul: 'Persediaan & Stok Obat',
                  subjudul: '${klinik.obat.length} data obat • '
                      '${klinik.obat.where((e) => e.stokMenipis).length} stok menipis • '
                      '${klinik.obat.where((e) => e.kedaluwarsa).length} kedaluwarsa',
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const StokObatPage())),
                ),
                const JudulBagian(
                  judul: 'Resep Masuk dari Dokter',
                ),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Cari No. RM, nomor riwayat, atau nama pasien',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _kataKunci = v),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      'Semua',
                      'Menunggu Verifikasi',
                      'Diproses',
                      'Diserahkan'
                    ]
                        .map((status) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(status),
                                selected: _filterStatus == status,
                                onSelected: (_) =>
                                    setState(() => _filterStatus = status),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 16),
                if (semua.isEmpty)
                  const KeadaanKosong(
                    icon: Icons.medication_outlined,
                    judul: 'Tidak ada resep yang cocok',
                    keterangan: 'Ganti pencarian/filter.',
                  )
                else
                  GridAtauList(
                    tinggiGrid: 232,
                    children: [
                      for (final rm in semua)
                        KartuInfo(
                          icon: Icons.medication,
                          judul: rm.namaPasien,
                          subjudul: 'No. RM ${rm.noRm} • No. Riwayat ${rm.id}\n'
                              'Dokter: ${rm.namaDokter}\n'
                              'Obat: ${rm.resep.map((r) => r.namaObat).join(', ')}',
                          chip: rm.statusResep,
                          onTap: () async {
                            final tersimpan = context.read<TersimpanProvider>();
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    DetailRekamMedisPage(rekamMedis: rm),
                              ),
                            );
                            await tersimpan.muat();
                          },
                        ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
