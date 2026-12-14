import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/klinik_provider.dart';
import '../../providers/pasien_provider.dart';
import '../../widgets/error_view.dart';
import '../../widgets/identity_footer.dart';
import '../../widgets/pasien_tile.dart';
import '../../widgets/tampilan_list_grid.dart';
import 'riwayat_pasien_page.dart';

/// Pasien yang ditangani pengguna yang sedang login (dokter
/// atau perawat): pasien yang konsultasinya ditujukan ke dia
/// atau penanggungnya dia. Pasien lain tidak ditampilkan.
class DaftarPasienPage extends StatefulWidget {
  const DaftarPasienPage({super.key});

  @override
  State<DaftarPasienPage> createState() => _DaftarPasienPageState();
}

class _DaftarPasienPageState extends State<DaftarPasienPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PasienProvider>().muat();
      context.read<KlinikProvider>().muat();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PasienProvider>();
    final klinik = context.watch<KlinikProvider>();
    final user = context.watch<AuthProvider>().user;
    final namaSaya = user?.nama ?? '';
    final perawat = user?.isPerawat ?? false;
    final idKonsultasiSaya = (perawat
            ? klinik.konsultasiPerawat(namaSaya, unit: user?.unit ?? '')
            : klinik.konsultasiDokter(namaSaya, spesialisasi: user?.spesialisasi ?? ''))
        .where((k) => k.status != 'Dibatalkan')
        .map((k) => k.pasienId)
        .toSet();
    final pasienSaya = provider.items
        .where((p) =>
            idKonsultasiSaya.contains(p.id) ||
            (!perawat &&
                namaSaya.isNotEmpty &&
                p.dokterPenanggung.toLowerCase() == namaSaya.toLowerCase()))
        .toList();
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(
        title: Text(
            perawat ? 'Pasien Tanggung Jawab Saya' : 'Pasien yang Ditangani'),
        actions: const [TombolListGrid()],
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null && provider.items.isEmpty
              ? ErrorView(
                  message: provider.error!,
                  onRetry: () => context.read<PasienProvider>().muat(),
                )
              : pasienSaya.isEmpty
                  ? KeadaanKosong(
                      icon: Icons.people_outline,
                      judul: perawat
                          ? 'Belum ada pasien tanggung jawab'
                          : 'Belum ada pasien yang ditangani',
                      keterangan: perawat
                          ? 'Pasien muncul setelah admin membuatkan konsultasi ke perawat ini.'
                          : 'Pasien muncul setelah admin membuatkan konsultasi ke dokter ini.',
                    )
                  : RefreshIndicator(
                      onRefresh: () async {
                        await context.read<PasienProvider>().muat();
                        if (context.mounted) {
                          await context.read<KlinikProvider>().muat();
                        }
                      },
                      child: DaftarListGrid(
                        itemCount: pasienSaya.length,
                        itemBuilder: (context, i) => PasienTile(
                          pasien: pasienSaya[i],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  RiwayatPasienPage(pasien: pasienSaya[i]),
                            ),
                          ),
                        ),
                      ),
                    ),
    );
  }
}
