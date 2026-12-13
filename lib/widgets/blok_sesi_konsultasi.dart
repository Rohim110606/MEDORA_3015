import 'package:flutter/material.dart';

import '../models/rekam_medis.dart';

/// Rekapan hasil satu sesi konsultasi dalam satu blok selebar
/// layar: tanggal dan tujuan sesi, lalu rekapan
/// per baris (keluhan, diagnosis, resep dan statusnya, tindak lanjut)
/// agar perkembangan pasien terbaca sesi demi sesi tanpa
/// berpindah-pindah kartu atau membuka halaman detail.
class BlokSesiKonsultasi extends StatelessWidget {
  const BlokSesiKonsultasi({
    super.key,
    required this.rekamMedis,
    this.onTap,
  });

  final RekamMedis rekamMedis;
  final VoidCallback? onTap;

  List<String> get _rekapan {
    final r = rekamMedis;
    final kalimat = <String>[
      if (r.keluhan.isNotEmpty) 'Keluhan: ${r.keluhan}.',
      if (r.diagnosa.isNotEmpty)
        'Diagnosis: ${r.diagnosa}'
            '${r.kodeIcd10.isEmpty ? '' : ' (${r.kodeIcd10})'}.',
      if (r.rencanaPengobatan.isNotEmpty) 'Rencana: ${r.rencanaPengobatan}.',
      if (r.resep.isNotEmpty)
        'Resep: ${r.resep.map((o) => [
              o.namaObat,
              if (o.dosis.isNotEmpty) o.dosis,
              if (o.aturan.isNotEmpty) o.aturan,
              if (o.jumlah.isNotEmpty) '(${o.jumlah})',
            ].join(' — ')).join('; ')}.',
      if (r.statusResep.isNotEmpty) 'Status resep: ${r.statusResep}.',
      if (r.tindakLanjut.isNotEmpty) 'Tindak lanjut: ${r.tindakLanjut}.',
      if (r.catatanDokter.isNotEmpty) 'Catatan dokter: ${r.catatanDokter}.',
    ];
    return kalimat.isEmpty
        ? ['Belum ada hasil konsultasi pada sesi ini.']
        : kalimat;
  }

  @override
  Widget build(BuildContext context) {
    final r = rekamMedis;
    final tujuan = [
      if (r.poli.isNotEmpty) r.poli,
      if (r.ruangan.isNotEmpty) r.ruangan,
      if (r.namaDokter.isNotEmpty)
        r.spesialisasiDokter.isEmpty
            ? r.namaDokter
            : '${r.namaDokter} • ${r.spesialisasiDokter}',
    ].join(' • ');
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.event_note, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Sesi ${r.tanggalKunjungan}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                  if (r.status.isNotEmpty) Chip(label: Text(r.status)),
                ],
              ),
              if (tujuan.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(tujuan,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ],
              const Divider(height: 20),
              const Text('Rekapan Hasil Konsultasi',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              for (final baris in _rekapan)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(baris),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
