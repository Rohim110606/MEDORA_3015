import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remed_3015/models/rekam_medis.dart';
import 'package:remed_3015/widgets/blok_sesi_konsultasi.dart';

void main() {
  testWidgets('satu blok berisi rekapan hasil satu sesi konsultasi',
      (tester) async {
    final rekam = RekamMedis.fromJson({
      'id': 1,
      'pasien_id': 2,
      'nama_pasien': 'Budi',
      'nama_dokter': 'dr. Syauqi',
      'tanggal_kunjungan': '2026-12-12',
      'keluhan': 'demam',
      'diagnosa': 'ISPA',
      'poli': 'Poli Umum',
      'ruangan': 'Ruang Periksa 1',
      'rencana_pengobatan': 'istirahat',
      'tindak_lanjut': 'kontrol 3 hari',
      'status': 'Selesai',
      'status_resep': 'Diproses',
      'resep': [
        {
          'nama_obat': 'Paracetamol',
          'dosis': '500mg',
          'aturan': '3 kali sehari',
          'jumlah': '10 tablet',
        }
      ],
    });
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: BlokSesiKonsultasi(rekamMedis: rekam)),
    ));
    expect(find.text('Sesi 2026-12-12'), findsOneWidget);
    expect(find.text('Rekapan Hasil Konsultasi'), findsOneWidget);
    expect(find.textContaining('Keluhan: demam.'), findsOneWidget);
    expect(find.textContaining('Diagnosis: ISPA.'), findsOneWidget);
    expect(find.textContaining('Paracetamol'), findsOneWidget);
    expect(find.text('Status resep: Diproses.'), findsOneWidget);
    expect(
        find.textContaining('Tindak lanjut: kontrol 3 hari.'), findsOneWidget);
  });
}
