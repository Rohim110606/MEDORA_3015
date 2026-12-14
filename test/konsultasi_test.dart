import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:remed_3015/data/klinik_database.dart';
import 'package:remed_3015/models/klinik.dart';
import 'package:remed_3015/providers/klinik_provider.dart';
import 'package:remed_3015/services/remed_service.dart';

class _MemoryKlinikStore implements KlinikStore {
  final _data = <String, Map<int, Map<String, dynamic>>>{};
  @override
  Future<void> simpan(String koleksi, int id, Map<String, dynamic> json) async {
    _data.putIfAbsent(koleksi, () => {})[id] = json;
  }

  @override
  Future<List<Map<String, dynamic>>> tampil(String koleksi) async =>
      (_data[koleksi] ?? {}).values.toList();

  @override
  Future<void> hapus(String koleksi, int id) async {
    _data[koleksi]?.remove(id);
  }
}

Konsultasi _konsultasi(int id, String tanggal, String jam) => Konsultasi(
      id: id,
      pasienId: 7,
      namaPasien: 'Jiyad Rifqi',
      noRm: 'RM-2026-003',
      poli: 'Poli Umum',
      namaDokter: 'Dokter A',
      namaPerawat: 'Perawat B',
      ruangan: 'Ruang Periksa 1',
      tanggal: tanggal,
      jam: jam,
      keluhan: 'Kontrol',
      dibuatPada: '2026-12-12T10:00:00',
    );

void main() {
  test('Tambah konsultasi: tujuan, waktu, terbaru di atas', () async {
    final provider = KlinikProvider(
        RemedService(client: MockClient((_) async => http.Response('[]', 200))),
        _MemoryKlinikStore());
    await provider.tambahKonsultasi(_konsultasi(-1, '2026-12-13', '09:00'));
    await provider.tambahKonsultasi(_konsultasi(-2, '2026-12-20', '10:00'));

    final pasien = provider.konsultasiPasien(7);
    expect(pasien.length, 2);
    // Yang terbaru tampil duluan, yang lama tidak tertimpa.
    expect(pasien.first.tanggal, '2026-12-20');
    expect(pasien.last.tanggal, '2026-12-13');
    expect(provider.konsultasiTerbaruPasien(7)?.jam, '10:00');
    expect(pasien.first.tujuan, 'Poli Umum • dr. Dokter A • Ruang Periksa 1');
    expect(pasien.first.status, 'Menunggu');

    // Nyambung ke dokter/perawat tujuan.
    expect(provider.konsultasiDokter('dokter a').length, 2);
    expect(provider.konsultasiPerawat('Perawat B').length, 2);
    expect(provider.konsultasiDokter('Dokter Lain'), isEmpty);

    // Dokter selesai memeriksa: status berubah, data tetap ada.
    await provider.ubahStatusKonsultasi(-2, 'Selesai');
    expect(provider.konsultasiTerbaruPasien(7)?.status, 'Selesai');
    expect(provider.konsultasiPasien(7).length, 2);
  });
}
