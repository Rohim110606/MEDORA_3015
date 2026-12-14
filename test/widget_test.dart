import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:remed_3015/main.dart';
import 'package:remed_3015/providers/auth_provider.dart';
import 'package:remed_3015/providers/rekam_medis_provider.dart';
import 'package:remed_3015/providers/settings_provider.dart';
import 'package:remed_3015/services/auth_service.dart';
import 'package:remed_3015/data/riwayat_database.dart';
import 'package:remed_3015/models/rekam_medis.dart';
import 'package:remed_3015/data/akun_database.dart';
import 'package:remed_3015/data/pasien_database.dart';
import 'package:remed_3015/models/app_user.dart';
import 'package:remed_3015/models/pasien.dart';
import 'package:remed_3015/providers/pasien_provider.dart';
import 'package:remed_3015/data/klinik_database.dart';
import 'package:remed_3015/providers/klinik_provider.dart';
import 'package:remed_3015/providers/tersimpan_provider.dart';
import 'package:remed_3015/services/remed_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Halaman login tampil saat belum masuk', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final service = RemedService();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<RemedService>.value(value: service),
          ChangeNotifierProvider(
              create: (_) =>
                  AuthProvider(ApiAuthService(service, _FakeAkunStore()))),
          ChangeNotifierProvider(create: (_) => RekamMedisProvider(service)),
          ChangeNotifierProvider(
              create: (_) => TersimpanProvider(_FakeStore())),
          ChangeNotifierProvider(
              create: (_) => PasienProvider(service, _FakePasienStore())),
          ChangeNotifierProvider(
              create: (_) => KlinikProvider(service, _FakeKlinikStore())),
          ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        ],
        child: const RemedApp(),
      ),
    );

    expect(find.text('Masuk ke MEDORA'), findsOneWidget);
    expect(find.textContaining('2411533015'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    // W1/W7: halaman daftar dapat dibuka dari login.
    expect(find.text('Belum punya akun? Daftar'), findsOneWidget);
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();
    expect(find.text('Daftar Akun Pasien'), findsOneWidget);
    expect(find.text('Daftar'), findsOneWidget);
  });

  test('Nama akun lama REMED tampil sebagai MEDORA', () {
    const user = AppUser(
      id: 1,
      nama: 'Admin REMED',
      email: 'admin@remed.id',
      password: 'uji',
      role: 'admin',
    );
    expect(user.namaTampil, 'Admin MEDORA');
  });
}

class _FakeStore implements RiwayatStore {
  @override
  Future<void> tambah(RekamMedis item) async {}
  @override
  Future<List<RekamMedis>> tampil() async => [];
  @override
  Future<void> hapus(int id) async {}
}

class _FakePasienStore implements PasienStore {
  @override
  Future<void> tambah(Pasien pasien) async {}
  @override
  Future<List<Pasien>> tampil() async => [];
  @override
  Future<void> hapus(int id) async {}
}

class _FakeAkunStore implements AkunStore {
  @override
  Future<void> simpan(AppUser user) async {}
  @override
  Future<AppUser?> cariEmail(String email) async => null;
  @override
  Future<List<AppUser>> tampilDokter() async => [];
  @override
  Future<List<AppUser>> tampilSemua() async => [];
  @override
  Future<void> hapus(String email) async {}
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
