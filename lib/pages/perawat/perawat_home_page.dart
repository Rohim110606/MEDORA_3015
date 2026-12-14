import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/klinik_provider.dart';
import '../../providers/pasien_provider.dart';
import '../../widgets/identity_footer.dart';
import '../../widgets/menu_peran.dart';
import '../../widgets/tampilan_list_grid.dart';
import '../dokter/daftar_pasien_page.dart';
import '../klinik/catatan_keperawatan_page.dart';
import '../klinik/konsultasi_page.dart';
import '../klinik/laboratorium_page.dart';
import '../settings_page.dart';

/// Dashboard perawat: pasien tanggung jawabnya, jadwal tugas,
/// daftar tindakan keperawatan, pencatatan kondisi pasien
/// (tanda vital + keluhan), manajemen tindakan, monitoring, dan
/// catatan keperawatan. Perawat tidak membuat diagnosis/resep.
class PerawatHomePage extends StatefulWidget {
  const PerawatHomePage({super.key});

  @override
  State<PerawatHomePage> createState() => _PerawatHomePageState();
}

class _PerawatHomePageState extends State<PerawatHomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PasienProvider>().muat();
      context.read<KlinikProvider>().muat();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    final pasien = context.watch<PasienProvider>().items;
    final klinik = context.watch<KlinikProvider>();
    // Pasien tanggung jawab = pasien yang konsultasinya
    // ditujukan ke perawat ini atau perawat penanggungnya
    // perawat ini. Pasien yang belum diarahkan ke perawat
    // mana pun tidak dihitung (sama seperti aturan dokter).
    final idKonsultasiSaya = klinik
        .konsultasiPerawat(user.nama, unit: user.unit)
        .where((k) => k.status != 'Dibatalkan')
        .map((k) => k.pasienId)
        .toSet();
    final tanggungJawab =
        pasien.where((p) => idKonsultasiSaya.contains(p.id)).toList();

    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(
        title: const Text('MEDORA Perawat'),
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
      body: RefreshIndicator(
        onRefresh: () async {
          final pasienProvider = context.read<PasienProvider>();
          final klinikProvider = context.read<KlinikProvider>();
          await pasienProvider.muat();
          await klinikProvider.muat();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            KepalaBagian(
              icon: Icons.health_and_safety,
              judul: 'Halo, ${user.namaTampil}',
              keterangan:
                  'Perawat${user.unit.isEmpty ? '' : ' • ${user.unit}'}',
            ),
            const JudulBagian(
              judul: 'Ringkasan Tugas',
            ),
            GridAtauList(
              tinggiGrid: 148,
              children: [
                KotakStatistik(
                    icon: Icons.people,
                    label: 'Pasien Tanggung Jawab',
                    nilai: '${tanggungJawab.length}'),
                KotakStatistik(
                    icon: Icons.assignment_turned_in,
                    label: 'Catatan Keperawatan',
                    nilai: '${klinik.catatanPerawat(user.nama).length}'),
              ],
            ),
            const JudulBagian(
              judul: 'Menu Utama Perawat',
            ),
            GridAtauList(
              children: [
                MenuPeran(
                  icon: Icons.event_note,
                  judul: 'Jadwal Konsultasi',
                  subjudul:
                      '${klinik.konsultasiPerawat(user.nama, unit: user.unit).where((e) => e.status != 'Selesai' && e.status != 'Dibatalkan').length} menunggu',
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => KonsultasiPage(
                              namaPerawat: user.nama,
                              unitPerawat: user.unit,
                              judul: 'Jadwal Konsultasi'))),
                ),
                MenuPeran(
                  icon: Icons.people,
                  judul: 'Pasien Tanggung Jawab Saya',
                  subjudul: '${tanggungJawab.length} pasien',
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const DaftarPasienPage())),
                ),
                MenuPeran(
                  icon: Icons.monitor_heart,
                  judul: 'Pencatatan Kondisi Pasien',
                  subjudul: 'Tanda vital, keluhan, dan tindakan',
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const CatatanKeperawatanPage())),
                ),
                MenuPeran(
                  icon: Icons.science,
                  judul: 'Hasil Laboratorium Pasien',
                  subjudul: 'Hasil lab pasien',
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const LaboratoriumPage())),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
