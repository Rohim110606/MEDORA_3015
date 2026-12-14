import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pasien.dart';
import '../models/rekam_medis.dart';
import '../providers/auth_provider.dart';
import '../providers/tersimpan_provider.dart';
import '../widgets/blok_sesi_konsultasi.dart';
import '../widgets/identity_footer.dart';
import '../widgets/tampilan_list_grid.dart';
import 'dokter/form_rekam_medis_page.dart';
import 'klinik/catatan_keperawatan_page.dart';
import 'klinik/laboratorium_page.dart';

/// Detail satu sesi rekam medis, tampil sama untuk semua peran:
/// rekapan hasil konsultasi satu blok per baris, lalu aksi
/// sesuai hak akses peran yang sedang login.
class DetailRekamMedisPage extends StatefulWidget {
  const DetailRekamMedisPage({super.key, required this.rekamMedis});

  final RekamMedis rekamMedis;

  @override
  State<DetailRekamMedisPage> createState() => _DetailRekamMedisPageState();
}

class _DetailRekamMedisPageState extends State<DetailRekamMedisPage> {
  late RekamMedis _rekam = widget.rekamMedis;

  Pasien get _pasien => Pasien(
        id: _rekam.pasienId,
        userId: 0,
        nama: _rekam.namaPasien,
        noRm: _rekam.noRm,
        poli: _rekam.poli,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(title: const Text('Detail Rekam Medis')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          KepalaBagian(
            icon: Icons.medical_information,
            judul: _rekam.namaPasien,
            keterangan: 'No. RM ${_rekam.noRm}',
          ),
          const SizedBox(height: 16),
          BlokSesiKonsultasi(rekamMedis: _rekam),
          const SizedBox(height: 8),
          _aksiPeran(context),
        ],
      ),
    );
  }

  /// Aksi sesuai hak akses lima akun: admin hanya lihat, dokter
  /// edit pemeriksaan/resep, perawat catatan keperawatan,
  /// apoteker hanya mengubah status resep, pasien read-only.
  Widget _aksiPeran(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null || user.isPasien) return const SizedBox.shrink();
    if (user.isAdmin) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.lock_outline),
          title: Text('Akses Admin Terbatas'),
          subtitle: Text('Hanya lihat.'),
        ),
      );
    }
    if (user.isDokter) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FormRekamMedisPage(
                    pasien: _pasien,
                    existing: _rekam,
                  ),
                ),
              );
              if (context.mounted) {
                await context.read<TersimpanProvider>().muat();
              }
            },
            icon: const Icon(Icons.edit_note),
            label: const Text('Edit Pemeriksaan / Diagnosis / Resep'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => CatatanKeperawatanPage(pasien: _pasien))),
            icon: const Icon(Icons.monitor_heart),
            label: const Text('Hasil Pemeriksaan Perawat'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => LaboratoriumPage(pasien: _pasien))),
            icon: const Icon(Icons.science),
            label: const Text('Laboratorium'),
          ),
        ],
      );
    }
    if (user.isPerawat) {
      return FilledButton.icon(
        onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => CatatanKeperawatanPage(pasien: _pasien))),
        icon: const Icon(Icons.monitor_heart),
        label: const Text('Catat Tanda Vital & Keluhan'),
      );
    }
    if (user.isApoteker) {
      // Apoteker cukup mengubah status resep. Status yang sama
      // langsung terlihat dokter dan pasien pada rekapan sesi.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Status Resep:',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              'Menunggu Verifikasi',
              'Diproses',
              'Diserahkan',
            ]
                .map((status) => ChoiceChip(
                      label: Text(status),
                      selected: _rekam.statusResep == status,
                      onSelected: (_) async {
                        final baru = _rekam.copyWith(statusResep: status);
                        await context.read<TersimpanProvider>().tambah(baru);
                        if (mounted) setState(() => _rekam = baru);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text(
                                  'Status resep ${_rekam.noRm}: $status')));
                        }
                      },
                    ))
                .toList(),
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }
}
