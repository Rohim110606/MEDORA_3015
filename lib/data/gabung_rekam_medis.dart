import '../models/rekam_medis.dart';

/// Menggabungkan rekam medis API dan lokal.
/// Salinan lokal dengan id yang sama adalah hasil edit
/// (admin mengedit riwayat, dokter mengedit resep, apoteker
/// mengubah status resep), jadi salinan lokal yang ditampilkan.
List<RekamMedis> gabungRekamMedis(
    List<RekamMedis> dariApi, List<RekamMedis> lokal) {
  final idsLokal = lokal.map((e) => e.id).toSet();
  final hasil = [
    ...lokal,
    ...dariApi.where((e) => !idsLokal.contains(e.id)),
  ];
  hasil.sort((a, b) => b.tanggalKunjungan.compareTo(a.tanggalKunjungan));
  return hasil;
}
