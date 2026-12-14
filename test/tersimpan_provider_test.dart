import 'package:flutter_test/flutter_test.dart';
import 'package:remed_3015/data/riwayat_database.dart';
import 'package:remed_3015/models/rekam_medis.dart';
import 'package:remed_3015/providers/tersimpan_provider.dart';

/// Fake store di memori — test tidak memakai database/jaringan asli (W8).
class MemoryRiwayatStore implements RiwayatStore {
  final _data = <int, RekamMedis>{};

  @override
  Future<void> tambah(RekamMedis item) async => _data[item.id] = item;

  @override
  Future<List<RekamMedis>> tampil() async => _data.values.toList();

  @override
  Future<void> hapus(int id) async => _data.remove(id);
}

RekamMedis contoh(int id) => RekamMedis(
      id: id,
      pasienId: 1,
      dokterId: 1,
      namaPasien: 'Abdur Rohim',
      namaDokter: 'dr. Sarah',
      tanggalKunjungan: '2026-11-10',
      keluhan: 'Sering haus',
      diagnosa: 'Diabetes Melitus Tipe 2',
      penyakit: const Penyakit(nama: 'Diabetes Melitus Tipe 2'),
    );

void main() {
  test('TersimpanProvider: tambah, tampil, hapus (W5)', () async {
    final provider = TersimpanProvider(MemoryRiwayatStore());

    await provider.tambah(contoh(1));
    expect(provider.items.length, 1);
    expect(provider.isTersimpan(1), isTrue);

    await provider.hapus(1);
    expect(provider.items, isEmpty);
    expect(provider.isTersimpan(1), isFalse);
  });

  test('itemsPerPasien hanya mengembalikan riwayat pasien itu', () async {
    final provider = TersimpanProvider(MemoryRiwayatStore());
    await provider.tambah(contoh(-1));
    await provider.tambah(
      const RekamMedis(
        id: -2,
        pasienId: 99,
        dokterId: 1,
        namaPasien: 'Pasien Lain',
        namaDokter: 'dr. Sarah',
        tanggalKunjungan: '2026-12-10',
        keluhan: 'Demam',
        diagnosa: 'Flu',
        penyakit: Penyakit(nama: 'Flu'),
      ),
    );

    expect(provider.itemsPerPasien(1).single.id, -1);
    expect(provider.itemsPerPasien(99).single.diagnosa, 'Flu');
    expect(provider.itemsPerPasien(123), isEmpty);
  });
}
