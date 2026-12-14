import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:remed_3015/data/klinik_database.dart';
import 'package:remed_3015/data/pasien_database.dart';
import 'package:remed_3015/data/riwayat_database.dart';
import 'package:remed_3015/models/app_user.dart';
import 'package:remed_3015/models/dokter.dart';
import 'package:remed_3015/models/klinik.dart';
import 'package:remed_3015/models/pasien.dart';
import 'package:remed_3015/models/rekam_medis.dart';
import 'package:remed_3015/pages/admin/admin_home_page.dart';
import 'package:remed_3015/pages/apoteker/apoteker_home_page.dart';
import 'package:remed_3015/pages/dokter/daftar_pasien_page.dart';
import 'package:remed_3015/pages/dokter/dokter_home_page.dart';
import 'package:remed_3015/pages/pasien/pasien_home_page.dart';
import 'package:remed_3015/pages/perawat/perawat_home_page.dart';
import 'package:remed_3015/providers/auth_provider.dart';
import 'package:remed_3015/providers/klinik_provider.dart';
import 'package:remed_3015/providers/pasien_provider.dart';
import 'package:remed_3015/providers/settings_provider.dart';
import 'package:remed_3015/providers/tersimpan_provider.dart';
import 'package:remed_3015/services/auth_service.dart';
import 'package:remed_3015/services/remed_service.dart';
import 'package:remed_3015/widgets/pasien_tile.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _pasien = Pasien(
  id: 1,
  userId: 0,
  nama: 'Budi Santoso',
  noRm: 'RM-2026-001',
  jenisKelamin: 'Laki-laki',
  golonganDarah: 'O',
  email: 'budi@mail.id',
  poli: 'Poli Umum',
  jadwalKontrol: 'Senin 09.00',
);

const _rekam = RekamMedis(
  id: 1,
  pasienId: 1,
  dokterId: 1,
  namaPasien: 'Budi Santoso',
  namaDokter: 'dr. Sarah Wijaya',
  tanggalKunjungan: '2026-12-12',
  keluhan: 'Demam',
  diagnosa: 'Infeksi Saluran Pernapasan Akut',
  penyakit: Penyakit(nama: 'ISPA', deskripsi: 'Infeksi saluran napas'),
  noRm: 'RM-2026-001',
  resep: [ResepObat(namaObat: 'Paracetamol', dosis: '500 mg')],
);

class _FakeService extends RemedService {
  @override
  Future<List<AppUser>> fetchUsers() async => const [];
  @override
  Future<List<Dokter>> fetchDokter() async => const [];
  @override
  Future<List<Pasien>> fetchPasien() async => const [_pasien];
  @override
  Future<List<RekamMedis>> fetchRekamMedis() async => const [_rekam];
  @override
  Future<List<AppUser>> fetchPerawat() async => const [];
  @override
  Future<List<Poli>> fetchPoli() async =>
      const [Poli(id: 1, nama: 'Poli Umum', keterangan: 'Pemeriksaan umum')];
  @override
  Future<List<Ruangan>> fetchRuangan() async =>
      const [Ruangan(id: 1, nama: 'Ruang 1', poli: 'Poli Umum')];
  @override
  Future<List<JadwalDokter>> fetchJadwalDokter() async => const [
        JadwalDokter(
          id: 1,
          namaDokter: 'dr. Sarah Wijaya',
          spesialisasi: 'Umum',
          poli: 'Poli Umum',
          ruangan: 'Ruang 1',
          hari: 'Senin',
          jam: '09.00',
        )
      ];
  @override
  Future<List<Obat>> fetchObat() async =>
      const [Obat(id: 1, nama: 'Paracetamol', stok: 50)];
  @override
  Future<List<CatatanKeperawatan>> fetchCatatanKeperawatan() async => const [];
  @override
  Future<List<HasilLab>> fetchLaboratorium() async => const [];
  @override
  Future<List<NotifikasiPasien>> fetchNotifikasi() async => const [];
}

class _FakeAuth implements AuthService {
  _FakeAuth(this.user);
  final AppUser user;
  @override
  // Sesi lama dimatikan saat aplikasi dibuka (null), lalu
  // pengguna login manual (user).
  Stream<AppUser?> authStateChanges() => Stream.fromIterable([null, user]);
  @override
  Future<AppUser?> login(String email, String password) async => user;
  @override
  Future<void> logout() async {}
  @override
  Future<void> resetPassword(String email) async {}
  @override
  Future<AppUser?> register(String nama, String email, String password,
          {String role = 'pasien', String spesialisasi = ''}) =>
      throw UnimplementedError();
  @override
  Future<AppUser?> daftarkanDokter(
          String nama, String email, String password, String spesialisasi) =>
      throw UnimplementedError();
  @override
  Future<AppUser?> daftarkanPasien(
          String nama, String email, String password, String telepon) =>
      throw UnimplementedError();
  @override
  Future<AppUser?> daftarkanPerawat(
          String nama, String email, String password, String unit) =>
      throw UnimplementedError();
}

class _FakeRiwayat implements RiwayatStore {
  @override
  Future<void> tambah(RekamMedis item) async {}
  @override
  Future<List<RekamMedis>> tampil() async => const [];
  @override
  Future<void> hapus(int id) async {}
}

class _FakePasienStore implements PasienStore {
  @override
  Future<void> tambah(Pasien pasien) async {}
  @override
  Future<List<Pasien>> tampil() async => const [];
  @override
  Future<void> hapus(int id) async {}
}

class _FakeKlinikStore implements KlinikStore {
  @override
  Future<void> simpan(
      String koleksi, int id, Map<String, dynamic> json) async {}
  @override
  Future<List<Map<String, dynamic>>> tampil(String koleksi) async => [];
  @override
  Future<void> hapus(String koleksi, int id) async {}
}

AppUser _user(String role) => AppUser(
      id: 1,
      nama: role == 'pasien' ? 'Budi Santoso' : 'Pengguna $role',
      email: role == 'pasien' ? 'budi@mail.id' : '$role@remed.id',
      password: '',
      role: role,
      spesialisasi: role == 'dokter' ? 'Umum' : '',
      unit: role == 'perawat' ? 'Poli Umum' : '',
    );

void main() {
  final halaman = <String, Widget>{
    'admin': const AdminHomePage(),
    'dokter': const DokterHomePage(),
    'perawat': const PerawatHomePage(),
    'apoteker': const ApotekerHomePage(),
    'pasien': const PasienHomePage(),
  };

  for (final grid in [true, false]) {
    for (final entry in halaman.entries) {
      testWidgets(
          'Dashboard ${entry.key} tampil tanpa overflow '
          '(${grid ? 'grid' : 'list'})', (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues({'is_grid': grid});
        final prefs = await SharedPreferences.getInstance();
        final service = _FakeService();
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              Provider<RemedService>.value(value: service),
              ChangeNotifierProvider(
                  create: (_) => AuthProvider(_FakeAuth(_user(entry.key)))),
              ChangeNotifierProvider(
                  create: (_) => PasienProvider(service, _FakePasienStore())),
              ChangeNotifierProvider(
                  create: (_) => KlinikProvider(service, _FakeKlinikStore())),
              ChangeNotifierProvider(
                  create: (_) => TersimpanProvider(_FakeRiwayat())),
              ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
            ],
            child: MaterialApp(
              home: Consumer<AuthProvider>(
                builder: (context, auth, _) =>
                    auth.user == null ? const SizedBox() : entry.value,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.textContaining('Menu Utama'), findsWidgets);
        // Gulir sampai bawah: kartu grid/list tidak boleh overflow.
        await tester.drag(
            find.byType(Scrollable).first, const Offset(0, -1200));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Kartu pasien hanya identitas, tanpa poli/jadwal kontrol',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => SettingsProvider(prefs),
        child: const MaterialApp(
          home: Scaffold(body: PasienTile(pasien: _pasien)),
        ),
      ),
    );
    expect(find.textContaining('No. RM RM-2026-001'), findsOneWidget);
    expect(find.textContaining('Poli Umum'), findsNothing);
    expect(find.textContaining('Kontrol:'), findsNothing);
    expect(find.textContaining('Senin 09.00'), findsNothing);
  });

  testWidgets('Perawat: pasien belum diarahkan tidak terhitung tanggung jawab',
      (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'is_grid': false});
    final prefs = await SharedPreferences.getInstance();
    final service = _FakeService();
    Widget bungkus(Widget halaman) => MultiProvider(
          providers: [
            Provider<RemedService>.value(value: service),
            ChangeNotifierProvider(
                create: (_) => AuthProvider(_FakeAuth(_user('perawat')))),
            ChangeNotifierProvider(
                create: (_) => PasienProvider(service, _FakePasienStore())),
            ChangeNotifierProvider(
                create: (_) => KlinikProvider(service, _FakeKlinikStore())),
            ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
          ],
          child: MaterialApp(
            home: Consumer<AuthProvider>(
              builder: (context, auth, _) =>
                  auth.user == null ? const SizedBox() : halaman,
            ),
          ),
        );
    // Budi dari API belum punya perawat penanggung dan belum ada
    // konsultasi ke perawat ini, jadi tanggung jawab harus 0.
    await tester.pumpWidget(bungkus(const PerawatHomePage()));
    await tester.pumpAndSettle();
    expect(find.text('Pasien Tanggung Jawab'), findsWidgets);
    expect(find.text('0 pasien'), findsOneWidget);
    expect(find.text('1 pasien'), findsNothing);
    // Daftar pasien perawat memakai aturan yang sama.
    await tester.pumpWidget(bungkus(const DaftarPasienPage()));
    await tester.pumpAndSettle();
    expect(find.text('Pasien Tanggung Jawab Saya'), findsOneWidget);
    expect(find.text('Belum ada pasien tanggung jawab'), findsOneWidget);
    expect(find.textContaining('Budi Santoso'), findsNothing);
  });
}
