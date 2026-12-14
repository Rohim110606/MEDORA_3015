import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../semua_rekam_medis_page.dart';
import '../settings_page.dart';
import 'daftar_dokter_page.dart';
import 'daftar_pasien_page.dart';
import '../../providers/klinik_provider.dart';
import '../../providers/pasien_provider.dart';
import '../../widgets/identity_footer.dart';
import '../../widgets/menu_peran.dart';
import '../../widgets/tampilan_list_grid.dart';
import '../klinik/catatan_keperawatan_page.dart';
import '../klinik/konsultasi_page.dart';
import '../klinik/laboratorium_page.dart';

/// Dashboard dokter: pasien yang ditangani, jadwal pemeriksaan,
/// riwayat konsultasi, pemeriksaan pasien, diagnosis, resep, dan
/// catatan medis termasuk laboratorium dan tindak lanjut.
class DokterHomePage extends StatefulWidget {
  const DokterHomePage({super.key});

  @override
  State<DokterHomePage> createState() => _DokterHomePageState();
}

class _DokterHomePageState extends State<DokterHomePage> {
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
    // Pasien ditangani = pasien yang konsultasinya ditujukan ke
    // dokter ini atau dokter penanggungnya dokter ini. Pasien
    // yang belum diarahkan ke dokter mana pun tidak dihitung.
    final idKonsultasiSaya = klinik
        .konsultasiDokter(user.nama, spesialisasi: user.spesialisasi)
        .where((k) => k.status != 'Dibatalkan')
        .map((k) => k.pasienId)
        .toSet();
    final ditangani = pasien
        .where((p) =>
            idKonsultasiSaya.contains(p.id) ||
            p.dokterPenanggung.toLowerCase() == user.nama.toLowerCase())
        .length;
    final jadwalSaya = klinik.jadwal
        .where((j) =>
            j.namaDokter.toLowerCase() == user.nama.toLowerCase() ||
            (user.spesialisasi.isNotEmpty &&
                j.spesialisasi == user.spesialisasi))
        .toList();
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(
        title: const Text('MEDORA Dokter'),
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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          KepalaBagian(
            icon: Icons.medical_services,
            judul: 'Halo, ${user.namaTampil}',
            keterangan:
                'Dokter${user.spesialisasi.isEmpty ? '' : ' • ${user.spesialisasi}'}',
          ),
          const JudulBagian(
            judul: 'Ringkasan Hari Ini',
          ),
          GridAtauList(
            tinggiGrid: 148,
            children: [
              KotakStatistik(
                  icon: Icons.people,
                  label: 'Pasien Ditangani',
                  nilai: '$ditangani'),
              KotakStatistik(
                  icon: Icons.schedule,
                  label: 'Jadwal Pemeriksaan',
                  nilai: '${jadwalSaya.length}'),
              KotakStatistik(
                  icon: Icons.science,
                  label: 'Lab Menunggu Hasil',
                  nilai:
                      '${klinik.lab.where((e) => e.status != 'Selesai' && (klinik.idPasienDokter(user.nama, spesialisasi: user.spesialisasi).contains(e.pasienId) || e.dimintaOleh.trim().toLowerCase() == user.nama.trim().toLowerCase())).length}'),
            ],
          ),
          const JudulBagian(
            judul: 'Menu Utama Dokter',
          ),
          GridAtauList(
            children: [
              MenuPeran(
                icon: Icons.event_note,
                judul: 'Konsultasi Masuk',
                subjudul:
                    '${klinik.konsultasiDokter(user.nama, spesialisasi: user.spesialisasi).where((e) => e.status != 'Selesai' && e.status != 'Dibatalkan').length} menunggu',
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => KonsultasiPage(
                            namaDokter: user.nama, spesialisasiDokter: user.spesialisasi, judul: 'Konsultasi Masuk'))),
              ),
              MenuPeran(
                icon: Icons.people,
                judul: 'Pasien yang Ditangani',
                subjudul: 'Pemeriksaan, diagnosis, resep',
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const DaftarPasienPage())),
              ),
              MenuPeran(
                icon: Icons.assignment,
                judul: 'Riwayat Konsultasi & Rekam Medis',
                subjudul: 'Diagnosis, resep, catatan',
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const SemuaRekamMedisPage())),
              ),
              MenuPeran(
                icon: Icons.monitor_heart,
                judul: 'Hasil Pemeriksaan Perawat',
                subjudul: 'Tanda vital dan keluhan',
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CatatanKeperawatanPage())),
              ),
              MenuPeran(
                icon: Icons.science,
                judul: 'Laboratorium',
                subjudul: 'Permintaan dan hasil lab',
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const LaboratoriumPage())),
              ),
              MenuPeran(
                icon: Icons.medical_services,
                judul: 'Dokter per Spesialisasi',
                subjudul: 'Dokter per bidang',
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const DaftarDokterPage())),
              ),
            ],
          ),
          if (jadwalSaya.isNotEmpty) ...[
            const JudulBagian(
              judul: 'Jadwal Pemeriksaan Saya',
            ),
            GridAtauList(
              tinggiGrid: 168,
              children: [
                for (final j in jadwalSaya)
                  KartuInfo(
                    icon: Icons.schedule,
                    judul: '${j.hari} ${j.jam}',
                    subjudul: '${j.poli} • ${j.ruangan}\n${j.namaDokter}',
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
