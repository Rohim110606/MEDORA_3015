import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:remed_3015/data/pasien_database.dart';
import 'package:remed_3015/models/pasien.dart';
import 'package:remed_3015/providers/pasien_provider.dart';
import 'package:remed_3015/services/remed_service.dart';

class MemoryPasienStore implements PasienStore {
  final _data = <int, Pasien>{};
  @override
  Future<void> tambah(Pasien pasien) async => _data[pasien.id] = pasien;
  @override
  Future<List<Pasien>> tampil() async => _data.values.toList();
  @override
  Future<void> hapus(int id) async => _data.remove(id);
}

void main() {
  test('Admin mendaftarkan pasien: No. RM otomatis & tampil di daftar',
      () async {
    final client = MockClient((request) async => http.Response(
          jsonEncode([
            {
              'id': 1,
              'user_id': 5,
              'nama': 'Abdur Rohim',
              'no_rm': 'RM-2026-001'
            }
          ]),
          200,
        ));
    final provider =
        PasienProvider(RemedService(client: client), MemoryPasienStore());

    await provider.muat();
    expect(provider.items.length, 1);

    final baru = await provider.daftarkan(
      nama: 'Pasien Baru',
      nik: '1371000000000009',
      tanggalLahir: '2005-01-01',
      jenisKelamin: 'Perempuan',
      golonganDarah: 'B',
      alamat: 'Padang',
      telepon: '081200000009',
      alergi: 'Tidak ada',
    );

    expect(baru.noRm, 'RM-2026-002');
    expect(provider.items.length, 2);
    expect(provider.items.first.nama, 'Pasien Baru');
    expect(provider.isLokal(baru), isTrue);
  });

  test('Pasien daftar sendiri langsung jadi data pasien admin', () async {
    final client = MockClient((request) async => http.Response('[]', 200));
    final provider =
        PasienProvider(RemedService(client: client), MemoryPasienStore());

    // Daftar mandiri dari halaman login.
    final mandiri =
        await provider.daftarkanMandiri('Pasien Mandiri', 'mandiri@mail.id');
    expect(mandiri.noRm, 'RM-2026-001');
    expect(provider.items.length, 1);
    expect(provider.cariEmail('mandiri@mail.id')?.nama, 'Pasien Mandiri');

    // Daftar ulang dengan email sama tidak membuat data kedua.
    final lagi =
        await provider.daftarkanMandiri('Pasien Mandiri', 'mandiri@mail.id');
    expect(lagi.id, mandiri.id);
    expect(provider.items.length, 1);

    // Admin melengkapi data pasien yang sama: No. RM tetap,
    // tidak ada data ganda.
    final dilengkapi = await provider.daftarkan(
      nama: 'Pasien Mandiri',
      nik: '1371000000000010',
      tanggalLahir: '2004-02-02',
      jenisKelamin: 'Laki-laki',
      golonganDarah: 'O',
      alamat: 'Padang',
      telepon: '081200000010',
      alergi: 'Tidak ada',
      email: 'mandiri@mail.id',
      poli: 'Poli Umum',
    );
    expect(dilengkapi.id, mandiri.id);
    expect(dilengkapi.noRm, mandiri.noRm);
    expect(dilengkapi.nik, '1371000000000010');
    expect(provider.items.length, 1);
  });

  test('Pasien dihapus lalu didaftarkan lagi email sama tidak dobel',
      () async {
    final client = MockClient((request) async => http.Response('[]', 200));
    final provider =
        PasienProvider(RemedService(client: client), MemoryPasienStore());

    final awal =
        await provider.daftarkanMandiri('Pasien Hapus', 'hapus@mail.id');
    await provider.hapus(awal);
    expect(provider.items, isEmpty);
    expect(provider.cariEmail('hapus@mail.id'), isNull);

    // Admin mendaftarkannya lagi dengan email yang sama: data lama
    // yang aktif kembali, id dan No. RM tetap, tidak ada data kedua.
    final kembali = await provider.daftarkan(
      nama: 'Pasien Hapus',
      nik: '',
      tanggalLahir: '',
      jenisKelamin: '',
      golonganDarah: '',
      alamat: '',
      telepon: '',
      alergi: '',
      email: 'hapus@mail.id',
    );
    expect(kembali.id, awal.id);
    expect(kembali.noRm, awal.noRm);
    expect(kembali.status, 'Aktif');
    expect(provider.items.length, 1);
  });
}
