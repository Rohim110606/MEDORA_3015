import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/pasien_provider.dart';
import '../settings_page.dart';
import '../tersimpan_page.dart';
import '../../models/pasien.dart';
import '../../providers/klinik_provider.dart';
import '../../widgets/menu_peran.dart';
import '../../widgets/tampilan_list_grid.dart';
import '../klinik/catatan_keperawatan_page.dart';
import '../klinik/konsultasi_page.dart';
import '../klinik/laboratorium_page.dart';
import '../../widgets/identity_footer.dart';

/// Dashboard pasien: profil, No. RM, pemeriksaan terakhir, riwayat
/// medis, informasi obat, hasil pemeriksaan, jadwal, dan notifikasi.
/// HANYA data miliknya sendiri, read-only.
class PasienHomePage extends StatefulWidget {
  const PasienHomePage({super.key});

  @override
  State<PasienHomePage> createState() => _PasienHomePageState();
}

class _PasienHomePageState extends State<PasienHomePage> {
  Pasien? _saya;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    await Future<void>.value();
    if (!mounted) return;
    final pasienProvider = context.read<PasienProvider>();
    final klinik = context.read<KlinikProvider>();
    final user = context.read<AuthProvider>().user!;
    await pasienProvider.muat();
    var saya = pasienProvider.cariEmail(user.email);
    saya ??= await pasienProvider.daftarkanMandiri(user.nama, user.email);
    _saya = saya;
    if (mounted) setState(() {});
    await klinik.muat();
    if (mounted) setState(() {});
  }

  Widget _dashboard(BuildContext context) {
    final saya = _saya!;
    final klinik = context.watch<KlinikProvider>();
    final notifikasi = klinik.notifikasiPasien(saya.id);
    final konsultasi = klinik.konsultasiPasien(saya.id);
    final terbaru = konsultasi.isEmpty ? null : konsultasi.first;
    final labSelesai =
        klinik.labPasien(saya.id).where((e) => e.status == 'Selesai').length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KartuInfo(
          icon: Icons.badge,
          judul: 'No. RM ${saya.noRm}',
          subjudul: [
            saya.nama,
            if (saya.nik.isNotEmpty) 'NIK: ${saya.nik}',
            if (saya.tanggalLahir.isNotEmpty) 'Lahir: ${saya.tanggalLahir}',
            if (saya.jenisKelamin.isNotEmpty)
              '${saya.jenisKelamin} • Gol. darah ${saya.golonganDarah}',
            if (saya.alamat.isNotEmpty) 'Alamat: ${saya.alamat}',
            if (saya.telepon.isNotEmpty) 'Telepon: ${saya.telepon}',
            if (saya.alergi.isNotEmpty) 'Alergi: ${saya.alergi}',
          ].join('\n'),
          chip: 'Profil Pasien',
        ),
        const JudulBagian(
          judul: 'Konsultasi Terbaru',
        ),
        if (terbaru == null)
          const KartuInfo(
            icon: Icons.event_note_outlined,
            judul: 'Belum ada konsultasi',
            subjudul: 'Ditambah admin dari data pasien.',
          )
        else
          KartuInfo(
            icon: Icons.event_note,
            judul: terbaru.tujuan,
            subjudul: [
              if (terbaru.waktu.isNotEmpty) terbaru.waktu,
              if (terbaru.namaPerawat.isNotEmpty)
                'Perawat: ${terbaru.namaPerawat}',
              if (terbaru.keluhan.isNotEmpty) terbaru.keluhan,
            ].join('\n'),
            chip: terbaru.status,
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => KonsultasiPage(
                        pasien: saya, judul: 'Konsultasi Saya'))),
          ),
        const JudulBagian(
          judul: 'Menu Utama Pasien',
        ),
        GridAtauList(
          children: [
            MenuPeran(
              icon: Icons.event_note,
              judul: 'Konsultasi Saya',
              subjudul: '${konsultasi.length} konsultasi',
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => KonsultasiPage(
                          pasien: saya, judul: 'Konsultasi Saya'))),
            ),
            MenuPeran(
              icon: Icons.science,
              judul: 'Hasil Pemeriksaan & Laboratorium',
              subjudul: '$labSelesai hasil selesai',
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => LaboratoriumPage(pasien: saya))),
            ),
            MenuPeran(
              icon: Icons.monitor_heart,
              judul: 'Riwayat Pemeriksaan Perawat',
              subjudul: 'Tanda vital dan keluhan',
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => CatatanKeperawatanPage(pasien: saya))),
            ),
          ],
        ),
        if (notifikasi.isNotEmpty) ...[
          const SizedBox(height: 12),
          KartuInfo(
            icon: Icons.notifications_active,
            judul: notifikasi.first.judul,
            subjudul: '${notifikasi.first.tanggal} • ${notifikasi.first.isi}',
            chip: 'Notifikasi',
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(
        title: const Text('MEDORA Pasien'),
        actions: [
          const TombolListGrid(),
          IconButton(
            icon: const Icon(Icons.bookmarks),
            tooltip: 'Tersimpan Lokal',
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const TersimpanPage())),
          ),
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
        onRefresh: _muat,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            KepalaBagian(
              icon: Icons.favorite,
              judul: 'Halo, ${user.namaTampil}',
              keterangan: 'Pasien • Riwayat, obat, laboratorium',
            ),
            const SizedBox(height: 16),
            if (_saya != null) _dashboard(context),
          ],
        ),
      ),
    );
  }
}
