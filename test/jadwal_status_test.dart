import 'package:flutter_test/flutter_test.dart';
import 'package:remed_3015/models/klinik.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:remed_3015/data/klinik_database.dart';
import 'package:remed_3015/providers/klinik_provider.dart';
import 'package:remed_3015/services/remed_service.dart';

class _Store implements KlinikStore {
  @override
  Future<void> simpan(String k, int id, Map<String, dynamic> j) async {}
  @override
  Future<List<Map<String, dynamic>>> tampil(String k) async => [];
  @override
  Future<void> hapus(String k, int id) async {}
}

void main() {
  test('jumlah pasien poli dan tabrakan jadwal ruangan/dokter', () {
    final klinik = KlinikProvider(RemedService(client: MockClient((_) async => http.Response('[]', 200))), _Store());
    klinik.konsultasi = [
      const Konsultasi(id: 1, pasienId: 1, namaPasien: 'A', poli: 'Poli Anak'),
      const Konsultasi(id: 2, pasienId: 1, namaPasien: 'A', poli: 'Poli Anak'),
      const Konsultasi(id: 3, pasienId: 2, namaPasien: 'B', poli: 'Poli Anak'),
      const Konsultasi(id: 4, pasienId: 3, namaPasien: 'C', poli: 'Poli Gigi'),
    ];
    expect(klinik.jumlahPasienPoli('Poli Anak'), 2);
    expect(klinik.jumlahPasienPoli('Poli Gigi'), 1);

    // Perawat ketat: hanya pasien yang ditujukan ke dia.
    klinik.konsultasi = [
      const Konsultasi(
          id: 1, pasienId: 1, namaPasien: 'A', poli: 'Poli Kandungan',
          namaPerawat: 'Perawat Kandungan'),
      const Konsultasi(
          id: 2, pasienId: 2, namaPasien: 'B', poli: 'Poli Penyakit Dalam',
          namaPerawat: 'Perawat Dalam'),
      const Konsultasi(id: 3, pasienId: 3, namaPasien: 'C'),
    ];
    expect(klinik.konsultasiPerawat('Perawat Dalam').map((e) => e.id), [2]);
    expect(klinik.konsultasiPerawat('Perawat Kandungan').map((e) => e.id), [1]);
    // Pasien poli penyakit dalam masuk perawat unit itu walau
    // nama perawat tujuannya bukan dia; kandungan tidak bocor.
    klinik.konsultasi = [
      const Konsultasi(
          id: 4, pasienId: 4, namaPasien: 'D', poli: 'Poli Penyakit Dalam'),
      const Konsultasi(
          id: 5, pasienId: 5, namaPasien: 'E', poli: 'Poli Kandungan'),
    ];
    expect(
        klinik
            .konsultasiPerawat('jiyad Rifqi Pasaribu',
                unit: 'Poli Penyakit Dalam')
            .map((e) => e.id),
        [4]);
    expect(
        klinik
            .konsultasiDokter('dr. Syauqi', spesialisasi: 'Penyakit Dalam')
            .map((e) => e.id),
        [4]);

    klinik.konsultasi = [
      const Konsultasi(
          id: 2, pasienId: 2, namaPasien: 'B', poli: 'Poli Penyakit Dalam',
          namaPerawat: 'Perawat Dalam'),
    ];
    // Catatan & lab juga ketat: perawat hanya catatannya sendiri
    // dan lab pasien tanggung jawabnya, bukan pasien perawat lain.
    klinik.catatan = [
      const CatatanKeperawatan(
          id: 1, pasienId: 1, namaPasien: 'A',
          namaPerawat: 'Perawat Kandungan'),
      const CatatanKeperawatan(
          id: 2, pasienId: 2, namaPasien: 'B', namaPerawat: 'Perawat Dalam'),
    ];
    expect(klinik.catatanPerawat('Perawat Dalam').map((e) => e.id), [2]);
    expect(klinik.idPasienPerawat('Perawat Dalam'), {2});
    klinik.lab = [
      const HasilLab(id: 1, pasienId: 1, namaPasien: 'A'),
      const HasilLab(id: 2, pasienId: 2, namaPasien: 'B'),
    ];
    expect(
        klinik
            .labPasienIds(klinik.idPasienPerawat('Perawat Dalam'))
            .map((e) => e.id),
        [2]);

    klinik.jadwal = [
      const JadwalDokter(
          id: 1,
          namaDokter: 'dr. A',
          ruangan: 'Ruang 1',
          hari: 'Senin',
          jam: '08.00-10.00'),
    ];
    // Ruangan sama, jam tumpang tindih: tabrakan.
    expect(
        klinik.tabrakanJadwal(const JadwalDokter(
            id: 2,
            namaDokter: 'dr. B',
            ruangan: 'Ruang 1',
            hari: 'Senin',
            jam: '09.00-11.00')),
        contains('sudah dipakai'));
    // Dokter sama di ruangan lain jam sama: tabrakan.
    expect(
        klinik.tabrakanJadwal(const JadwalDokter(
            id: 3,
            namaDokter: 'dr. A',
            ruangan: 'Ruang 2',
            hari: 'Senin',
            jam: '09.00-11.00')),
        contains('sudah punya jadwal'));
    // Jam setelahnya / hari lain: aman.
    expect(
        klinik.tabrakanJadwal(const JadwalDokter(
            id: 4,
            namaDokter: 'dr. B',
            ruangan: 'Ruang 1',
            hari: 'Senin',
            jam: '10.00-12.00')),
        isNull);
    expect(
        klinik.tabrakanJadwal(const JadwalDokter(
            id: 5,
            namaDokter: 'dr. B',
            ruangan: 'Ruang 1',
            hari: 'Selasa',
            jam: '08.00-10.00')),
        isNull);
  });
}
