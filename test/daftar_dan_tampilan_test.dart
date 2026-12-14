import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:remed_3015/data/akun_database.dart';
import 'package:remed_3015/models/app_user.dart';
import 'package:remed_3015/pages/login_page.dart';
import 'package:remed_3015/data/pasien_database.dart';
import 'package:remed_3015/models/pasien.dart';
import 'package:remed_3015/providers/auth_provider.dart';
import 'package:remed_3015/providers/pasien_provider.dart';
import 'package:remed_3015/providers/settings_provider.dart';
import 'package:remed_3015/services/auth_service.dart';
import 'package:remed_3015/services/remed_service.dart';
import 'package:remed_3015/widgets/tampilan_list_grid.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryAkunStore implements AkunStore {
  final _data = <String, AppUser>{};
  @override
  Future<void> simpan(AppUser user) async => _data[user.email] = user;
  @override
  Future<AppUser?> cariEmail(String email) async => _data[email];
  @override
  Future<List<AppUser>> tampilDokter() async =>
      _data.values.where((u) => u.isDokter).toList();
  @override
  Future<List<AppUser>> tampilSemua() async => _data.values.toList();
  @override
  Future<void> hapus(String email) async => _data.remove(email);
}

/// Meniru perilaku Firebase: sesaat setelah akun dibuat, sesi
/// otomatis "sudah login" muncul, lalu signOut mengirim null.
class _FirebaseLikeAuthService implements AuthService {
  final _controller = StreamController<AppUser?>.broadcast();
  static const _pasien = AppUser(
    id: 0,
    nama: 'Pasien Baru',
    email: 'baru@mail.id',
    password: '',
    role: 'pasien',
  );

  @override
  Stream<AppUser?> authStateChanges() => _controller.stream;

  @override
  Future<AppUser?> register(String nama, String email, String password,
      {String role = 'pasien', String spesialisasi = ''}) async {
    _controller.add(_pasien); // sesi otomatis Firebase
    Future<void>.delayed(const Duration(milliseconds: 30), () {
      _controller.add(null); // signOut
    });
    return _pasien;
  }

  @override
  Future<AppUser?> login(String email, String password) async {
    _controller.add(_pasien);
    return _pasien;
  }

  @override
  Future<void> logout() async => _controller.add(null);
  @override
  Future<void> resetPassword(String email) async {}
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

void main() {
  test('Sesi otomatis sesudah daftar tidak membuka dashboard', () async {
    final auth = AuthProvider(_FirebaseLikeAuthService());
    final ok = await auth.register('Pasien Baru', 'baru@mail.id', 'rahasia1');
    expect(ok, isTrue);
    // Peristiwa sesi otomatis Firebase tidak boleh masuk dashboard.
    expect(auth.user, isNull);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(auth.user, isNull);
    // Login manual sesudahnya tetap bisa masuk.
    final masuk = await auth.login('baru@mail.id', 'rahasia1');
    expect(masuk, isTrue);
    expect(auth.user?.isPasien, isTrue);
    auth.dispose();
  });

  testWidgets('Tombol Daftar kembali ke halaman login', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final auth =
        AuthProvider(ApiAuthService(RemedService(), _MemoryAkunStore()));
    final pasienProvider = PasienProvider(RemedService(), _MemoryPasienStore());
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: pasienProvider),
        ],
        child: const MaterialApp(home: LoginPage()),
      ),
    );

    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();
    expect(find.text('Daftar Akun Pasien'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Pasien Baru');
    await tester.enterText(find.byType(TextFormField).at(1), 'baru@mail.id');
    await tester.enterText(find.byType(TextFormField).at(2), 'rahasia1');
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Daftar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
    await tester.pumpAndSettle();

    // Kembali ke login (bukan dashboard) dengan pesan terdaftar.
    expect(find.text('Masuk ke MEDORA'), findsOneWidget);
    expect(find.textContaining('Terdaftar. Silakan masuk.'), findsOneWidget);
    // Data pasiennya langsung terbentuk untuk admin, No. RM otomatis.
    expect(pasienProvider.items.length, 1);
    expect(pasienProvider.items.first.nama, 'Pasien Baru');
    expect(pasienProvider.items.first.email, 'baru@mail.id');
    expect(pasienProvider.items.first.noRm, 'RM-2026-001');
    expect(auth.user, isNull);
  });

  testWidgets('Tombol kanan atas mengganti tampilan grid dan list',
      (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => SettingsProvider(prefs),
        child: const MaterialApp(
          home: Scaffold(
            appBar: _AppBarUji(),
            body: Padding(
              padding: EdgeInsets.all(16),
              child: GridAtauList(
                children: [
                  KartuInfo(
                    icon: Icons.people,
                    judul: 'Menu Satu',
                    subjudul: 'Keterangan fungsi menu satu',
                  ),
                  KartuInfo(
                    icon: Icons.science,
                    judul: 'Menu Dua',
                    subjudul: 'Keterangan fungsi menu dua',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // Bawaan grid: dua kartu berdampingan, ikon tombol = list.
    expect(find.byIcon(Icons.view_list), findsOneWidget);
    final satuGrid = tester.getTopLeft(find.text('Menu Satu'));
    final duaGrid = tester.getTopLeft(find.text('Menu Dua'));
    expect(duaGrid.dx, greaterThan(satuGrid.dx));
    expect(duaGrid.dy, satuGrid.dy);

    await tester.tap(find.byIcon(Icons.view_list));
    await tester.pumpAndSettle();

    // List: dua kartu bertumpuk, ikon tombol = grid.
    expect(find.byIcon(Icons.grid_view), findsOneWidget);
    final satuList = tester.getTopLeft(find.text('Menu Satu'));
    final duaList = tester.getTopLeft(find.text('Menu Dua'));
    expect(duaList.dx, satuList.dx);
    expect(duaList.dy, greaterThan(satuList.dy));
  });

  testWidgets('KepalaBagian punya animasi implicit selain Hero',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: KepalaBagian(
            icon: Icons.local_hospital,
            judul: 'Halo',
            keterangan: 'MEDORA 3015',
          ),
        ),
      ),
    );
    expect(find.byType(TweenAnimationBuilder<double>), findsOneWidget);
    await tester.pumpAndSettle();
    final opacity = tester.widget<Opacity>(find.byType(Opacity).first);
    expect(opacity.opacity, 1);
    expect(find.text('Halo'), findsOneWidget);
  });
}

class _AppBarUji extends StatelessWidget implements PreferredSizeWidget {
  const _AppBarUji();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Uji Tampilan'),
      actions: const [TombolListGrid()],
    );
  }
}

class _MemoryPasienStore implements PasienStore {
  final _data = <int, Pasien>{};
  @override
  Future<void> tambah(Pasien pasien) async => _data[pasien.id] = pasien;
  @override
  Future<List<Pasien>> tampil() async => _data.values.toList();
  @override
  Future<void> hapus(int id) async => _data.remove(id);
}
