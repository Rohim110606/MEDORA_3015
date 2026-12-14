import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pasien.dart';
import '../../models/rekam_medis.dart';
import '../../data/gabung_rekam_medis.dart';
import '../../providers/auth_provider.dart';
import '../../providers/klinik_provider.dart';
import '../../providers/tersimpan_provider.dart';
import '../../services/remed_service.dart';
import '../../widgets/menu_peran.dart';
import '../../widgets/blok_sesi_konsultasi.dart';
import '../../widgets/tampilan_list_grid.dart';
import '../klinik/catatan_keperawatan_page.dart';
import '../klinik/laboratorium_page.dart';
import 'form_rekam_medis_page.dart';
import '../../widgets/identity_footer.dart';

/// Riwayat satu pasien: gabungan data API dan lokal (SQLite).
/// Dokter mencatat hasil pemeriksaan/diagnosis/resep dari sini;
/// admin hanya melihat terbatas, perawat melihat catatan dan
/// riwayat sesuai kewenangannya.
class RiwayatPasienPage extends StatefulWidget {
  const RiwayatPasienPage({super.key, required this.pasien});

  final Pasien pasien;

  @override
  State<RiwayatPasienPage> createState() => _RiwayatPasienPageState();
}

class _RiwayatPasienPageState extends State<RiwayatPasienPage> {
  Future<List<RekamMedis>>? _dariApi;

  @override
  void initState() {
    super.initState();
    // Pasien lokal (id negatif) belum ada di API, jadi hanya SQLite.
    if (widget.pasien.id > 0) {
      _dariApi = context
          .read<RemedService>()
          .fetchRiwayatPasien(widget.pasien.id)
          .catchError((_) => <RekamMedis>[]);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<TersimpanProvider>().muat();
      if (mounted) await context.read<KlinikProvider>().muat();
    });
  }

  Future<void> _buatBaru() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FormRekamMedisPage(pasien: widget.pasien),
      ),
    );
    if (mounted) await context.read<TersimpanProvider>().muat();
  }

  @override
  Widget build(BuildContext context) {
    final lokal =
        context.watch<TersimpanProvider>().itemsPerPasien(widget.pasien.id);
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(
        title: Text('Riwayat ${widget.pasien.nama}'),
        actions: const [TombolListGrid()],
      ),
      floatingActionButton: context.watch<AuthProvider>().user?.isDokter == true
          ? FloatingActionButton.extended(
              onPressed: _buatBaru,
              icon: const Icon(Icons.note_add),
              label: const Text('Catat Pemeriksaan'),
            )
          : null,
      body: FutureBuilder<List<RekamMedis>>(
        future: _dariApi,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              lokal.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = gabungRekamMedis(snapshot.data ?? [], lokal)
            ..sort((a, b) {
              final tanggal = b.tanggalKunjungan.compareTo(a.tanggalKunjungan);
              return tanggal != 0 ? tanggal : b.id.compareTo(a.id);
            });
          final konsultasi = context
              .watch<KlinikProvider>()
              .konsultasiPasien(widget.pasien.id);
          final user = context.watch<AuthProvider>().user;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              KartuInfo(
                icon: Icons.person,
                judul: widget.pasien.nama,
                subjudul: [
                  'NIK: ${widget.pasien.nik}',
                  'Lahir: ${widget.pasien.tanggalLahir}',
                  '${widget.pasien.jenisKelamin} • Gol. darah ${widget.pasien.golonganDarah}',
                  if (widget.pasien.alamat.isNotEmpty)
                    'Alamat: ${widget.pasien.alamat}',
                  if (widget.pasien.telepon.isNotEmpty)
                    'Telepon: ${widget.pasien.telepon}',
                  if (widget.pasien.alergi.isNotEmpty)
                    'Alergi: ${widget.pasien.alergi}',
                ].join('\n'),
                chip: widget.pasien.status,
              ),
              const JudulBagian(
                judul: 'Konsultasi',
              ),
              if (konsultasi.isEmpty)
                const KartuInfo(
                  icon: Icons.event_note_outlined,
                  judul: 'Belum ada konsultasi',
                  subjudul: 'Ditambah admin dari data pasien.',
                )
              else
                GridAtauList(
                  tinggiGrid: 216,
                  children: [
                    for (final item in konsultasi)
                      KartuInfo(
                        icon: Icons.event_note,
                        judul: item.tujuan,
                        subjudul: [
                          if (item.waktu.isNotEmpty) item.waktu,
                          if (item.namaPerawat.isNotEmpty)
                            'Perawat: ${item.namaPerawat}',
                          if (item.keluhan.isNotEmpty) item.keluhan,
                        ].join('\n'),
                        chip: item.status,
                        onTap:
                            user?.isDokter == true && item.status != 'Selesai' && item.status != 'Dibatalkan'
                                ? () async {
                                    final tersimpan =
                                        context.read<TersimpanProvider>();
                                    final klinikProvider =
                                        context.read<KlinikProvider>();
                                    await Navigator.push<bool>(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => FormRekamMedisPage(
                                          pasien: widget.pasien,
                                          konsultasiId: item.id,
                                          keluhanAwal: item.keluhan,
                                        ),
                                      ),
                                    );
                                    await tersimpan.muat();
                                    await klinikProvider.muat();
                                  }
                                : null,
                      ),
                  ],
                ),
              const JudulBagian(
                judul: 'Pemeriksaan Penunjang',
              ),
              GridAtauList(
                tinggiGrid: 176,
                children: [
                  MenuPeran(
                    icon: Icons.monitor_heart,
                    judul: 'Hasil Pemeriksaan Perawat',
                    subjudul: 'Tanda vital dan tindakan',
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                CatatanKeperawatanPage(pasien: widget.pasien))),
                  ),
                  MenuPeran(
                    icon: Icons.science,
                    judul: 'Laboratorium',
                    subjudul: 'Permintaan dan hasil lab',
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                LaboratoriumPage(pasien: widget.pasien))),
                  ),
                ],
              ),
              const JudulBagian(
                judul: 'Riwayat Rekam Medis',
              ),
              if (items.isEmpty)
                const KeadaanKosong(
                  icon: Icons.assignment_outlined,
                  judul: 'Belum ada rekam medis',
                  keterangan: 'Tekan Catat Pemeriksaan.',
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final item in items)
                      BlokSesiKonsultasi(
                        rekamMedis: item,
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}
