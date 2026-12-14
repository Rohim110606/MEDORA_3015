import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/tersimpan_provider.dart';
import '../widgets/rekam_medis_tile.dart';
import '../widgets/tampilan_list_grid.dart';
import 'detail_rekam_medis_page.dart';
import '../widgets/identity_footer.dart';

/// Rekam medis yang disimpan pengguna di SQLite (W5).
/// Geser item ke samping untuk menghapus (swipe-to-delete, W6).
class TersimpanPage extends StatelessWidget {
  const TersimpanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.watch<TersimpanProvider>().items;
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(
        title: const Text('Tersimpan Lokal'),
        actions: const [TombolListGrid()],
      ),
      body: items.isEmpty
          ? const KeadaanKosong(
              icon: Icons.bookmark_border,
              judul: 'Belum ada yang disimpan',
              keterangan: 'Simpan dari detail rekam medis.',
            )
          : DaftarListGrid(
              itemCount: items.length,
              itemBuilder: (context, i) {
                final item = items[i];
                return Dismissible(
                  key: ValueKey(item.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) =>
                      context.read<TersimpanProvider>().hapus(item.id),
                  child: RekamMedisTile(
                    rekamMedis: item,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailRekamMedisPage(rekamMedis: item),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
