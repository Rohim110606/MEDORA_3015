import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/akun_database.dart';
import '../../data/gabung_rekam_medis.dart';
import '../../data/riwayat_database.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pasien_provider.dart';
import '../../services/remed_service.dart';
import '../../widgets/identity_footer.dart';
import '../../widgets/menu_peran.dart';
import '../../widgets/tampilan_list_grid.dart';
import '../semua_rekam_medis_page.dart';
import '../settings_page.dart';
import 'data_administrasi_page.dart';
import 'form_dokter_page.dart';
import 'form_perawat_page.dart';
import 'manajemen_pengguna_page.dart';
import 'form_pasien_page.dart';
import '../klinik/konsultasi_page.dart';
import 'kelola_pasien_page.dart';

/// Home admin: ringkasan jumlah data (API + lokal) + akses kelola.
/// Angka dihitung ulang setiap kembali dari halaman lain, sehingga
/// pasien/dokter/rekam medis yang baru ditambahkan langsung
/// menambah jumlahnya.
class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  static const _ikonStatistik = <String, IconData>{
    'Pasien': Icons.people,
    'Dokter': Icons.medical_services,
    'Perawat': Icons.health_and_safety,
    'Statistik Rekam Medis': Icons.assignment,
    'Resep Menunggu Verifikasi': Icons.medication,
  };

  late Future<Map<String, int>> _future;

  @override
  void initState() {
    super.initState();
    _future = _ringkasan();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => context.read<PasienProvider>().muat());
  }

  Future<Map<String, int>> _ringkasan() async {
    final s = context.read<RemedService>();
    final pasienProvider = context.read<PasienProvider>();
    final users = await s.fetchUsers();
    final dokterApi = await s.fetchDokter();
    final akunLokal = await AkunDatabase().tampilSemua();
    final dokterLokal = akunLokal.where((u) => u.isDokter).toList();
    final perawatLokal = akunLokal.where((u) => u.isPerawat).toList();
    var perawatApi = 0;
    try {
      perawatApi = (await s.fetchPerawat()).length;
    } catch (_) {}
    await pasienProvider.muat();
    final pasien = pasienProvider.items;
    final rekamApi = await s.fetchRekamMedis();
    final rekamLokal = await RiwayatDatabase().tampil();
    final rekam = gabungRekamMedis(rekamApi, rekamLokal);

    final dokterBaru =
        dokterLokal.where((d) => !users.any((u) => u.email == d.email)).length;

    return {
      'Pasien': pasien.length,
      'Dokter': dokterApi.length + dokterBaru,
      'Perawat': perawatApi +
          perawatLokal
              .where((u) => !users.any((x) => x.email == u.email))
              .length,
      'Statistik Rekam Medis': rekam.length,
      'Resep Menunggu Verifikasi':
          rekam.where((r) => r.statusResep == 'Menunggu Verifikasi').length,
    };
  }

  Future<void> _buka(Widget halaman) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => halaman));
    if (mounted) {
      setState(() {
        _future = _ringkasan();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(
        title: const Text('MEDORA Admin'),
        actions: [
          const TombolListGrid(),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _buka(const SettingsPage()),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: FutureBuilder<Map<String, int>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = {...?snapshot.data};
          // Jumlah pasien diambil langsung dari PasienProvider,
          // sumber yang sama dengan Manajemen Data Pasien, agar
          // angkanya selalu sama dengan daftar yang tampil.
          data['Pasien'] = context.watch<PasienProvider>().items.length;
          return RefreshIndicator(
            onRefresh: () async {
              await context.read<PasienProvider>().muat();
              if (mounted) {
                setState(() {
                  _future = _ringkasan();
                });
              }
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                KepalaBagian(
                  icon: Icons.admin_panel_settings,
                  judul: 'Halo, ${user.namaTampil}',
                  keterangan: 'Admin • Akun, pasien, poli, jadwal, ruangan',
                ),
                const JudulBagian(
                  judul: 'Ringkasan Data',
                ),
                GridAtauList(
                  tinggiGrid: 132,
                  children: [
                    for (final e in data.entries)
                      KotakStatistik(
                        label: e.key,
                        nilai: '${e.value}',
                        icon: _ikonStatistik[e.key] ?? Icons.bar_chart,
                      ),
                  ],
                ),
                const JudulBagian(
                  judul: 'Menu Utama Admin',
                ),
                GridAtauList(
                  children: [
                    MenuPeran(
                      icon: Icons.person_add,
                      judul: 'Daftarkan Pasien Baru',
                      subjudul: 'Pasien dan akun baru',
                      onTap: () => _buka(const FormPasienPage()),
                    ),
                    MenuPeran(
                      icon: Icons.people,
                      judul: 'Manajemen Data Pasien',
                      subjudul: 'Identitas dan No. RM pasien',
                      onTap: () => _buka(const KelolaPasienPage()),
                    ),
                    MenuPeran(
                      icon: Icons.manage_accounts,
                      judul: 'Manajemen Pengguna',
                      subjudul: 'Akun dan hak akses',
                      onTap: () => _buka(const ManajemenPenggunaPage()),
                    ),
                    MenuPeran(
                      icon: Icons.medical_services,
                      judul: 'Daftarkan Dokter',
                      subjudul: 'Akun dokter baru',
                      onTap: () => _buka(const FormDokterPage()),
                    ),
                    MenuPeran(
                      icon: Icons.health_and_safety,
                      judul: 'Daftarkan Perawat',
                      subjudul: 'Akun perawat baru',
                      onTap: () => _buka(const FormPerawatPage()),
                    ),
                    MenuPeran(
                      icon: Icons.local_hospital,
                      judul: 'Data Administrasi',
                      subjudul: 'Poli, jadwal, ruangan',
                      onTap: () => _buka(const DataAdministrasiPage()),
                    ),
                    MenuPeran(
                      icon: Icons.event_note,
                      judul: 'Semua Konsultasi',
                      subjudul: 'Jadwal konsultasi pasien',
                      onTap: () => _buka(
                          const KonsultasiPage(judul: 'Semua Konsultasi')),
                    ),
                    MenuPeran(
                      icon: Icons.assignment,
                      judul: 'Statistik Rekam Medis',
                      subjudul: 'Rekam medis dan obat',
                      onTap: () => _buka(const SemuaRekamMedisPage()),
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
