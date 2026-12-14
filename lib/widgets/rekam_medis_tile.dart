import 'package:flutter/material.dart';

import '../models/rekam_medis.dart';
import 'tampilan_list_grid.dart';

/// Kartu satu rekam medis pada daftar riwayat (grid/list).
/// Judulnya diagnosis; keterangannya pasien, tanggal, dokter, dan
/// obat, dengan label status kunjungan/resep di bawahnya.
class RekamMedisTile extends StatelessWidget {
  const RekamMedisTile({super.key, required this.rekamMedis, this.onTap});

  final RekamMedis rekamMedis;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final keterangan = [
      if (rekamMedis.namaPasien.isNotEmpty) rekamMedis.namaPasien,
      if (rekamMedis.noRm.isNotEmpty) 'No. RM ${rekamMedis.noRm}',
      rekamMedis.tanggalKunjungan,
      if (rekamMedis.namaDokter.isNotEmpty) rekamMedis.namaDokter,
      if (rekamMedis.resep.isNotEmpty)
        'Obat: ${rekamMedis.resep.map((r) => r.namaObat).join(', ')}',
    ].join(' \u2022 ');
    final warna = Theme.of(context).colorScheme.primary;
    return KartuInfo(
      icon: Icons.medical_information,
      judul: rekamMedis.diagnosa,
      subjudul: keterangan,
      chip: rekamMedis.resep.isEmpty
          ? rekamMedis.status
          : 'Resep: ${rekamMedis.statusResep}',
      ikonWidget: Hero(
        tag: 'rekam-${rekamMedis.id}',
        child: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: warna.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(Icons.medical_information, color: warna, size: 26),
        ),
      ),
      onTap: onTap,
    );
  }
}
