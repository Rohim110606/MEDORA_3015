import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/gabung_rekam_medis.dart';
import '../models/rekam_medis.dart';
import '../providers/auth_provider.dart';
import '../providers/tersimpan_provider.dart';
import '../services/remed_service.dart';
import '../widgets/error_view.dart';
import '../widgets/rekam_medis_tile.dart';
import '../widgets/tampilan_list_grid.dart';
import 'detail_rekam_medis_page.dart';
import '../widgets/identity_footer.dart';

/// Semua rekapan medis pasien di sistem.
/// Dokter dapat memfilter berdasarkan spesialisasi; admin melihat
/// semuanya untuk ditulis/diedit dari halaman detail.
class SemuaRekamMedisPage extends StatefulWidget {
  const SemuaRekamMedisPage({super.key});

  @override
  State<SemuaRekamMedisPage> createState() => _SemuaRekamMedisPageState();
}

class _SemuaRekamMedisPageState extends State<SemuaRekamMedisPage> {
  Future<List<RekamMedis>>? _dariApi;
  String _filterSpesialisasi = 'Semua';
  String _kataKunci = '';

  @override
  void initState() {
    super.initState();
    _dariApi = context.read<RemedService>().fetchRekamMedis();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => context.read<TersimpanProvider>().muat());
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    final lokal = context.watch<TersimpanProvider>().items;
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(
        title: const Text('Semua Rekam Medis'),
        actions: const [TombolListGrid()],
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
          final semua = gabungRekamMedis(snapshot.data ?? [], lokal);
          final spesialisasi = <String>{
            'Semua',
            if (user.isDokter && user.spesialisasi.isNotEmpty)
              user.spesialisasi,
            ...semua
                .map((e) => e.spesialisasiDokter)
                .where((s) => s.isNotEmpty),
          }.toList();
          final tampil = semua.where((e) {
            final cocokSpesialisasi = _filterSpesialisasi == 'Semua' ||
                e.spesialisasiDokter == _filterSpesialisasi;
            final q = _kataKunci.toLowerCase();
            final cocokKata = q.isEmpty ||
                e.namaPasien.toLowerCase().contains(q) ||
                e.diagnosa.toLowerCase().contains(q) ||
                e.noRm.toLowerCase().contains(q);
            return cocokSpesialisasi && cocokKata;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Cari nama pasien, diagnosa, atau No. RM',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _kataKunci = v),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: spesialisasi
                      .map((s) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(s),
                              selected: _filterSpesialisasi == s,
                              onSelected: (_) =>
                                  setState(() => _filterSpesialisasi = s),
                            ),
                          ))
                      .toList(),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: JudulBagian(
                  judul: 'Daftar Rekam Medis',
                ),
              ),
              Expanded(
                child: tampil.isEmpty
                    ? const KeadaanKosong(
                        icon: Icons.assignment_outlined,
                        judul: 'Tidak ada rekam medis yang cocok',
                        keterangan: 'Ganti pencarian/filter.',
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          setState(() => _dariApi =
                              context.read<RemedService>().fetchRekamMedis());
                          await context.read<TersimpanProvider>().muat();
                        },
                        child: DaftarListGrid(
                          itemCount: tampil.length,
                          itemBuilder: (context, i) => RekamMedisTile(
                            rekamMedis: tampil[i],
                            onTap: () async {
                              final tersimpan =
                                  context.read<TersimpanProvider>();
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailRekamMedisPage(
                                      rekamMedis: tampil[i]),
                                ),
                              );
                              await tersimpan.muat();
                            },
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
