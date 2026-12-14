import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:remed_3015/services/remed_service.dart';

void main() {
  test('fetchRekamMedis membaca daftar dari respons JSON', () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode([
          {
            'id': 1,
            'pasien_id': 1,
            'dokter_id': 1,
            'nama_pasien': 'A',
            'nama_dokter': 'B',
            'tanggal_kunjungan': '2026-11-10',
            'keluhan': 'x',
            'diagnosa': 'DM',
            'penyakit': {'nama': 'DM'},
          }
        ]),
        200,
      );
    });

    final service = RemedService(client: client);
    final hasil = await service.fetchRekamMedis();
    expect(hasil.single.diagnosa, 'DM');
  });

  test('fetchRekamMedis melempar exception bila status bukan 2xx', () async {
    final client = MockClient((request) async => http.Response('no', 404));
    final service = RemedService(client: client);
    expect(service.fetchRekamMedis(), throwsA(isA<RemedServiceException>()));
  });
}
