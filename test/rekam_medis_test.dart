import 'package:flutter_test/flutter_test.dart';
import 'package:remed_3015/models/rekam_medis.dart';

void main() {
  test('RekamMedis.fromJson membaca detail penyakit & resep', () {
    final rm = RekamMedis.fromJson({
      'id': 1,
      'pasien_id': 1,
      'dokter_id': 1,
      'nama_pasien': 'Abdur Rohim',
      'nama_dokter': 'dr. Sarah',
      'tanggal_kunjungan': '2026-11-10',
      'keluhan': 'Sering haus',
      'diagnosa': 'Diabetes Melitus Tipe 2',
      'kode_icd10': 'E11',
      'penyakit': {
        'nama': 'Diabetes Melitus Tipe 2',
        'kategori': 'Metabolik',
        'deskripsi': 'Gula darah tinggi',
        'penyebab': 'Resistensi insulin',
        'gejala': ['Sering haus'],
        'komplikasi': 'Ginjal',
      },
      'tanda_vital': {'gula_darah': '214 mg/dL'},
      'resep': [
        {'nama_obat': 'Metformin 500 mg', 'dosis': '2x1'}
      ],
      'status': 'Selesai',
    });

    expect(rm.diagnosa, 'Diabetes Melitus Tipe 2');
    expect(rm.penyakit.gejala, ['Sering haus']);
    expect(rm.resep.single.namaObat, 'Metformin 500 mg');
    expect(rm.toJson()['kode_icd10'], 'E11');
  });
}
