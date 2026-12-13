import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import 'tampilan_list_grid.dart';

/// Kartu menu dashboard per peran: ikon berwarna, judul, dan
/// keterangan fungsi menu. Bentuknya mengikuti tampilan grid/list
/// yang dipilih pengguna (lihat [KartuInfo]).
class MenuPeran extends StatelessWidget {
  const MenuPeran({
    super.key,
    required this.icon,
    required this.judul,
    required this.subjudul,
    required this.onTap,
  });
  final IconData icon;
  final String judul;
  final String subjudul;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return KartuInfo(
      icon: icon,
      judul: judul,
      subjudul: subjudul,
      onTap: onTap,
    );
  }
}

/// Kotak statistik dashboard: angka besar, label, dan ikon
/// penjelas agar arti angkanya langsung terbaca.
class KotakStatistik extends StatelessWidget {
  const KotakStatistik({
    super.key,
    required this.label,
    required this.nilai,
    this.icon = Icons.bar_chart,
    this.onTap,
  });
  final String label;
  final String nilai;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final grid = context.watch<SettingsProvider>().isGrid;
    final angka = Text(nilai,
        style: Theme.of(context)
            .textTheme
            .headlineSmall
            ?.copyWith(fontWeight: FontWeight.bold));
    final teksLabel = Text(label,
        style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12));
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          // Grid: ikon, angka, label bertumpuk di tengah kartu.
          // List: satu baris mendatar selebar layar (ikon kiri,
          // label tengah, angka kanan) agar rapi seperti menu list.
          child: grid
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: scheme.primary),
                    const SizedBox(height: 6),
                    angka,
                    const SizedBox(height: 2),
                    Text(label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: scheme.onSurfaceVariant, fontSize: 12)),
                  ],
                )
              : Row(
                  children: [
                    Icon(icon, color: scheme.primary),
                    const SizedBox(width: 14),
                    Expanded(child: teksLabel),
                    angka,
                  ],
                ),
        ),
      ),
    );
  }
}

/// Form dialog sederhana berisi beberapa field teks.
/// Mengembalikan map label -> isi, atau null bila dibatalkan.
Future<Map<String, String>?> dialogFormulir(
  BuildContext context, {
  required String judul,
  required List<String> field,
  Map<String, String> awal = const {},
  String tombol = 'Simpan',
}) async {
  final controllers = {
    for (final f in field) f: TextEditingController(text: awal[f] ?? '')
  };
  final hasil = await showDialog<Map<String, String>>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(judul),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final f in field)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: controllers[f],
                  decoration: InputDecoration(
                      labelText: f, border: const OutlineInputBorder()),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal')),
        FilledButton(
          onPressed: () => Navigator.pop(
              context, {for (final f in field) f: controllers[f]!.text.trim()}),
          child: Text(tombol),
        ),
      ],
    ),
  );
  // Tunggu animasi tutup dialog selesai sebelum dispose,
  // kalau tidak muncul layar merah _dependents.isEmpty.
  Future<void>.delayed(const Duration(milliseconds: 400), () {
    for (final c in controllers.values) {
      c.dispose();
    }
  });
  return hasil;
}
