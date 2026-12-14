import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/akun_database.dart';
import '../../models/app_user.dart';
import '../../models/dokter.dart';
import '../../services/remed_service.dart';
import '../../widgets/error_view.dart';
import '../../widgets/identity_footer.dart';
import '../../widgets/tampilan_list_grid.dart';

/// Dokter-dokter REMED dibagi per spesialisasinya:
/// data API ditambah dokter yang mendaftar lewat aplikasi.
class DaftarDokterPage extends StatefulWidget {
  const DaftarDokterPage({super.key});

  @override
  State<DaftarDokterPage> createState() => _DaftarDokterPageState();
}

class _DaftarDokterPageState extends State<DaftarDokterPage> {
  late Future<Map<String, List<String>>> _future;

  @override
  void initState() {
    super.initState();
    _future = _muat();
  }

  Future<Map<String, List<String>>> _muat() async {
    final service = context.read<RemedService>();
    final List<Dokter> dariApi = await service.fetchDokter();
    final List<AppUser> terdaftar = await AkunDatabase().tampilDokter();
    final grup = <String, List<String>>{};
    for (final d in dariApi) {
      grup
          .putIfAbsent(d.spesialisasi, () => [])
          .add('${d.nama}\n${d.jadwal} • ${d.ruangan}');
    }
    for (final d in terdaftar) {
      final spesialisasi = d.spesialisasi.isEmpty ? 'Umum' : d.spesialisasi;
      grup
          .putIfAbsent(spesialisasi, () => [])
          .add('${d.nama}\n${d.email} (terdaftar lewat aplikasi)');
    }
    return grup;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(
        title: const Text('Dokter per Spesialisasi'),
        actions: const [TombolListGrid()],
      ),
      body: FutureBuilder<Map<String, List<String>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: snapshot.error.toString(),
              onRetry: () {
                setState(() {
                  _future = _muat();
                });
              },
            );
          }
          final grup = snapshot.data ?? {};
          final kunci = grup.keys.toList()..sort();
          if (kunci.isEmpty) {
            return const KeadaanKosong(
              icon: Icons.medical_services_outlined,
              judul: 'Belum ada dokter terdaftar',
              keterangan: 'Dokter didaftarkan admin.',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const KepalaBagian(
                icon: Icons.medical_services,
                judul: 'Dokter per Spesialisasi',
                keterangan: 'Jadwal dan ruangan dokter.',
              ),
              const SizedBox(height: 8),
              for (final spesialisasi in kunci)
                Card(
                  margin: const EdgeInsets.only(top: 10),
                  child: ExpansionTile(
                    leading: const Icon(Icons.medical_services),
                    title: Text(spesialisasi,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${grup[spesialisasi]!.length} dokter'),
                    childrenPadding: const EdgeInsets.all(12),
                    children: [
                      GridAtauList(
                        tinggiGrid: 176,
                        children: [
                          for (final nama in grup[spesialisasi]!)
                            KartuInfo(
                              icon: Icons.person,
                              judul: nama.split('\n').first,
                              subjudul: nama.split('\n').skip(1).join('\n'),
                              chip: spesialisasi,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
