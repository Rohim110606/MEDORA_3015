import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/klinik.dart';
import '../../models/pasien.dart';
import '../../providers/auth_provider.dart';
import '../../providers/klinik_provider.dart';
import '../../providers/pasien_provider.dart';
import '../../widgets/identity_footer.dart';
import '../../widgets/tampilan_list_grid.dart';
import '../dokter/riwayat_pasien_page.dart';

/// Daftar konsultasi, terbaru di atas. Dipakai admin (semua /
/// per pasien), dokter (yang ditujukan ke dia), perawat (yang
/// ditujukan ke dia), dan pasien (miliknya sendiri).
class KonsultasiPage extends StatefulWidget {
  const KonsultasiPage({
    super.key,
    this.pasien,
    this.namaDokter,
    this.spesialisasiDokter = '',
    this.namaPerawat,
    this.unitPerawat = '',
    this.judul = 'Konsultasi',
  });

  final Pasien? pasien;
  final String? namaDokter;
  final String spesialisasiDokter;
  final String? namaPerawat;
  final String unitPerawat;
  final String judul;

  @override
  State<KonsultasiPage> createState() => _KonsultasiPageState();
}

class _KonsultasiPageState extends State<KonsultasiPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<KlinikProvider>().muat();
      if (mounted) await context.read<PasienProvider>().muat();
    });
  }

  List<Konsultasi> _daftar(KlinikProvider klinik) {
    if (widget.pasien != null) {
      return klinik.konsultasiPasien(widget.pasien!.id);
    }
    if (widget.namaDokter != null) {
      return klinik.konsultasiDokter(widget.namaDokter!, spesialisasi: widget.spesialisasiDokter);
    }
    if (widget.namaPerawat != null) {
      return klinik.konsultasiPerawat(widget.namaPerawat!, unit: widget.unitPerawat);
    }
    return klinik.konsultasi;
  }

  Future<void> _buka(Konsultasi item) async {
    final pasienProvider = context.read<PasienProvider>();
    Pasien? pasien = widget.pasien;
    for (final p in pasienProvider.items) {
      if (p.id == item.pasienId) pasien = p;
    }
    if (pasien == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Data pasien konsultasi ini tidak ditemukan')));
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RiwayatPasienPage(pasien: pasien!)),
    );
    if (mounted) await context.read<KlinikProvider>().muat();
  }

  @override
  Widget build(BuildContext context) {
    final klinik = context.watch<KlinikProvider>();
    final user = context.watch<AuthProvider>().user;
    final daftar = _daftar(klinik);
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(
        title: Text(widget.judul),
        actions: const [TombolListGrid()],
      ),
      body: daftar.isEmpty
          ? const KeadaanKosong(
              icon: Icons.event_note_outlined,
              judul: 'Belum ada konsultasi',
              keterangan: 'Ditambah admin dari data pasien.',
            )
          : RefreshIndicator(
              onRefresh: () => context.read<KlinikProvider>().muat(),
              child: DaftarListGrid(
                itemCount: daftar.length,
                itemBuilder: (context, i) {
                  final item = daftar[i];
                  return KartuInfo(
                    icon: Icons.event_note,
                    judul: widget.pasien != null
                        ? item.tujuan
                        : '${item.namaPasien} • ${item.noRm}',
                    subjudul: [
                      if (widget.pasien == null && item.tujuan.isNotEmpty)
                        item.tujuan,
                      if (item.waktu.isNotEmpty) item.waktu,
                      if (item.namaPerawat.isNotEmpty)
                        'Perawat: ${item.namaPerawat}',
                      if (item.keluhan.isNotEmpty) item.keluhan,
                    ].join('\n'),
                    chip: item.status,
                    // Status pengerjaan pasien hanya hak perawat;
                    // admin hanya boleh menghapus data konsultasi.
                    trailing: user?.isPerawat == true
                        ? PopupMenuButton<String>(
                            icon: const Icon(Icons.assignment_turned_in_outlined),
                            onSelected: (v) => context
                                .read<KlinikProvider>()
                                .ubahStatusKonsultasi(item.id, v),
                            itemBuilder: (context) => [
                              for (final s in const [
                                'Menunggu',
                                'Siap Ditangani',
                                'Sedang Ditangani',
                                'Selesai',
                              ])
                                if (s != item.status)
                                  PopupMenuItem(
                                      value: s, child: Text('Status: $s')),
                            ],
                          )
                        : user?.isAdmin == true
                            ? PopupMenuButton<String>(
                                onSelected: (v) async {
                                  if (v == 'hapus') {
                                    await context
                                        .read<KlinikProvider>()
                                        .hapusKonsultasi(item.id);
                                  }
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                      value: 'hapus',
                                      child: Text('Hapus Konsultasi')),
                                ],
                              )
                            : null,
                    onTap: () => _buka(item),
                  );
                },
              ),
            ),
    );
  }
}
