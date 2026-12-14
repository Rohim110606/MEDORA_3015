import 'package:flutter_test/flutter_test.dart';
import 'package:remed_3015/data/akun_database.dart';
import 'package:remed_3015/models/app_user.dart';
import 'package:remed_3015/services/auth_service.dart';
import 'package:remed_3015/services/remed_service.dart';

class MemoryAkunStore implements AkunStore {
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

void main() {
  test('Dokter tidak dapat daftar sendiri; admin yang mendaftarkan', () async {
    final auth = ApiAuthService(RemedService(), MemoryAkunStore());

    // Daftar publik sebagai dokter ditolak.
    expect(
      () => auth.register('Penyusup', 'usil@mail.id', 'rahasia123',
          role: 'dokter', spesialisasi: 'Umum'),
      throwsStateError,
    );

    // Admin mendaftarkan dokter: akun tersimpan dengan spesialisasi,
    // lalu dokter dapat login dengan email/password tersebut.
    final dokter = await auth.daftarkanDokter('dr. Sarah Wijaya, Sp.PD',
        'sarah@remed.id', 'dokter123', 'Penyakit Dalam');
    expect(dokter?.isDokter, isTrue);
    expect(dokter?.spesialisasi, 'Penyakit Dalam');

    final masuk = await auth.login('sarah@remed.id', 'dokter123');
    expect(masuk?.isDokter, isTrue);
  });

  test('Admin mengatur ulang password sementara user', () async {
    final store = MemoryAkunStore();
    final auth = ApiAuthService(RemedService(), store);
    final pasien = await auth.daftarkanPasien(
        'Budi Santoso', 'budi@mail.id', 'awal123', '081200000001');
    expect(pasien?.password, 'awal123');

    // Admin melihat password tersimpan lalu mengatur ulang.
    await store.simpan(pasien!.copyWith(password: 'baru456'));
    expect((await store.cariEmail('budi@mail.id'))?.password, 'baru456');
    expect(await auth.login('budi@mail.id', 'baru456'), isNotNull);
  });
}
