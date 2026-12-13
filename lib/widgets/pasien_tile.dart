import 'package:flutter/material.dart';

import '../models/pasien.dart';
import 'tampilan_list_grid.dart';

/// Kartu satu pasien pada daftar pasien (grid/list).
/// Judulnya nama pasien; keterangannya hanya identitas ringkas
/// (No. RM, jenis kelamin, golongan darah, telepon). Poli dan
/// jadwal bukan identitas — itu tujuan/waktu konsultasi.
class PasienTile extends StatelessWidget {
  const PasienTile({super.key, required this.pasien, this.onTap});

  final Pasien pasien;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final keterangan = [
      'No. RM ${pasien.noRm}',
      if (pasien.jenisKelamin.isNotEmpty) pasien.jenisKelamin,
      if (pasien.golonganDarah.isNotEmpty) 'Gol. darah ${pasien.golonganDarah}',
      if (pasien.telepon.isNotEmpty) pasien.telepon,
    ].join(' \u2022 ');
    return KartuInfo(
      icon: Icons.person,
      judul: pasien.nama,
      subjudul: keterangan,
      chip: pasien.status,
      onTap: onTap,
    );
  }
}
