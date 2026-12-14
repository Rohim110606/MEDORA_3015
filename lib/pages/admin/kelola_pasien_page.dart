import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/akun_database.dart';
import '../../models/app_user.dart';
import '../../models/pasien.dart';
import '../../providers/pasien_provider.dart';
import '../../widgets/error_view.dart';
import '../../widgets/identity_footer.dart';
import '../../widgets/tampilan_list_grid.dart';
import '../dokter/riwayat_pasien_page.dart';
import '../klinik/konsultasi_page.dart';
import 'form_konsultasi_page.dart';

/// Manajemen data pasien oleh admin: menambah pasien baru,
/// mengubah identitas, menghapus/menonaktifkan sesuai kebijakan,
/// dan mengelola nomor rekam medis.
class KelolaPasienPage extends StatefulWidget {
  const KelolaPasienPage({super.key});

  @override
  State<KelolaPasienPage> createState() => _KelolaPasienPageState();
}

class _KelolaPasienPageState extends State<KelolaPasienPage> {
  String _kataKunci = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => context.read<PasienProvider>().muat());
  }

  /// Ubah identitas pasien: hanya 10 data identitas. Poli, dokter,
  /// perawat, dan jadwal bukan identitas — itu tujuan/waktu
  /// konsultasi, diatur lewat Tambah Konsultasi. Tanggal lahir
  /// dipilih dari kalender sistem, bukan diketik sendiri.
  Future<void> _ubah(Pasien pasien) async {
    final nama = TextEditingController(text: pasien.nama);
    final noRm = TextEditingController(text: pasien.noRm);
    final nik = TextEditingController(text: pasien.nik);
    final alamat = TextEditingController(text: pasien.alamat);
    final telepon = TextEditingController(text: pasien.telepon);
    final alergi = TextEditingController(text: pasien.alergi);
    var tanggalLahir = DateTime.tryParse(pasien.tanggalLahir);
    var jenisKelamin =
        pasien.jenisKelamin.isEmpty ? 'Laki-laki' : pasien.jenisKelamin;
    var golonganDarah =
        pasien.golonganDarah.isEmpty ? 'O' : pasien.golonganDarah;
    var status = pasien.status.isEmpty ? 'Aktif' : pasien.status;

    String tanggalTeks(DateTime? t) => t == null
        ? 'Belum dipilih'
        : '${t.year.toString().padLeft(4, '0')}-'
            '${t.month.toString().padLeft(2, '0')}-'
            '${t.day.toString().padLeft(2, '0')}';

    final simpan = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          Widget field(TextEditingController c, String label,
                  {TextInputType? keyboard}) =>
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: c,
                  keyboardType: keyboard,
                  decoration: InputDecoration(
                      labelText: label, border: const OutlineInputBorder()),
                ),
              );
          Widget dropdown(String label, String nilai, List<String> pilihan,
                  ValueChanged<String> onChanged) =>
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<String>(
                  initialValue: pilihan.contains(nilai) ? nilai : pilihan.first,
                  decoration: InputDecoration(
                      labelText: label, border: const OutlineInputBorder()),
                  items: pilihan
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setStateDialog(() => onChanged(v));
                  },
                ),
              );
          return AlertDialog(
            title: const Text('Ubah Identitas Pasien'),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView(
                shrinkWrap: true,
                children: [
                  field(nama, 'Nama'),
                  field(noRm, 'No. RM'),
                  field(nik, 'NIK', keyboard: TextInputType.number),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Tanggal Lahir'),
                    subtitle: Text(tanggalTeks(tanggalLahir)),
                    trailing: const Icon(Icons.calendar_month),
                    onTap: () async {
                      final dipilih = await showDatePicker(
                        context: context,
                        initialDate: tanggalLahir ?? DateTime(2000),
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                      );
                      if (dipilih != null) {
                        setStateDialog(() => tanggalLahir = dipilih);
                      }
                    },
                  ),
                  const SizedBox(height: 4),
                  dropdown(
                      'Jenis Kelamin',
                      jenisKelamin,
                      const ['Laki-laki', 'Perempuan'],
                      (v) => jenisKelamin = v),
                  dropdown('Golongan Darah', golonganDarah,
                      const ['A', 'B', 'AB', 'O'], (v) => golonganDarah = v),
                  field(alamat, 'Alamat'),
                  field(telepon, 'Telepon', keyboard: TextInputType.phone),
                  field(alergi, 'Alergi'),
                  dropdown('Status', status, const ['Aktif', 'Nonaktif'],
                      (v) => status = v),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Batal')),
              FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Simpan')),
            ],
          );
        },
      ),
    );
    if (simpan != true || !mounted) return;
    await context.read<PasienProvider>().simpanPerubahan(pasien.copyWith(
          nama: nama.text.trim(),
          noRm: noRm.text.trim(),
          nik: nik.text.trim(),
          tanggalLahir: tanggalLahir == null
              ? pasien.tanggalLahir
              : tanggalTeks(tanggalLahir),
          jenisKelamin: jenisKelamin,
          golonganDarah: golonganDarah,
          alamat: alamat.text.trim(),
          telepon: telepon.text.trim(),
          alergi: alergi.text.trim(),
          status: status,
        ));
  }

  Future<void> _hapus(Pasien pasien) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Data Pasien?'),
        content: Text(
            'Data ${pasien.nama} (${pasien.noRm}) akan dihapus dari daftar '
            'sesuai kebijakan dan akunnya hilang dari Manajemen Pengguna '
            'serta tidak bisa masuk lagi. Riwayat rekam medisnya tidak '
            'ikut terhapus.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (yakin == true && mounted) {
      await context.read<PasienProvider>().hapus(pasien);
      // Akun login pasien yang sama ikut ditandai 'Dihapus' agar
      // hilang dari Manajemen Pengguna dan tidak bisa masuk lagi.
      // Penanda ini disimpan per email (kunci utama akun lokal),
      // jadi bila admin mendaftarkannya lagi dengan email yang
      // sama, satu akun itu yang aktif kembali, tidak dobel.
      final email = pasien.email.trim();
      if (email.isNotEmpty) {
        final akunStore = AkunDatabase();
        final akun = await akunStore.cariEmail(email);
        await akunStore.simpan(akun?.copyWith(status: 'Dihapus') ??
            AppUser(
              id: 0,
              nama: pasien.nama,
              email: email,
              password: '',
              role: 'pasien',
              status: 'Dihapus',
            ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PasienProvider>();
    final daftar = provider.items.where((p) {
      final q = _kataKunci.toLowerCase();
      return q.isEmpty ||
          p.nama.toLowerCase().contains(q) ||
          p.noRm.toLowerCase().contains(q);
    }).toList();
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(
        title: const Text('Manajemen Data Pasien'),
        actions: const [TombolListGrid()],
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null && provider.items.isEmpty
              ? ErrorView(
                  message: provider.error!,
                  onRetry: () => context.read<PasienProvider>().muat(),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: TextField(
                        decoration: const InputDecoration(
                          labelText: 'Cari nama atau No. RM',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (v) => setState(() => _kataKunci = v),
                      ),
                    ),
                    Expanded(
                      child: daftar.isEmpty
                          ? const KeadaanKosong(
                              icon: Icons.people_outline,
                              judul: 'Belum ada pasien',
                              keterangan:
                                  'Daftarkan lewat menu Daftarkan Pasien Baru.',
                            )
                          : RefreshIndicator(
                              onRefresh: () =>
                                  context.read<PasienProvider>().muat(),
                              child: DaftarListGrid(
                                padding:
                                    const EdgeInsets.fromLTRB(12, 0, 12, 96),
                                itemCount: daftar.length,
                                itemBuilder: (context, i) {
                                  final pasien = daftar[i];
                                  return KartuInfo(
                                    icon: Icons.person,
                                    judul: pasien.nama,
                                    subjudul: 'No. RM ${pasien.noRm}'
                                        '${pasien.telepon.isEmpty ? '' : '\n${pasien.telepon}'}',
                                    chip: pasien.status,
                                    trailing: PopupMenuButton<String>(
                                      onSelected: (v) {
                                        if (v == 'riwayat') {
                                          Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (_) =>
                                                      RiwayatPasienPage(
                                                          pasien: pasien)));
                                        }
                                        if (v == 'ubah') _ubah(pasien);
                                        if (v == 'konsultasi') {
                                          Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (_) =>
                                                      FormKonsultasiPage(
                                                          pasien: pasien)));
                                        }
                                        if (v == 'lihat_konsultasi') {
                                          Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (_) => KonsultasiPage(
                                                      pasien: pasien,
                                                      judul:
                                                          'Konsultasi ${pasien.nama}')));
                                        }
                                        if (v == 'nonaktif') {
                                          context
                                              .read<PasienProvider>()
                                              .simpanPerubahan(pasien.copyWith(
                                                  status: pasien.status ==
                                                          'Nonaktif'
                                                      ? 'Aktif'
                                                      : 'Nonaktif'));
                                        }
                                        if (v == 'hapus') _hapus(pasien);
                                      },
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(
                                            value: 'riwayat',
                                            child: Text('Lihat Riwayat')),
                                        const PopupMenuItem(
                                            value: 'ubah',
                                            child: Text(
                                                'Ubah Identitas & No. RM')),
                                        const PopupMenuItem(
                                            value: 'konsultasi',
                                            child: Text('Tambah Konsultasi')),
                                        const PopupMenuItem(
                                            value: 'lihat_konsultasi',
                                            child: Text('Lihat Konsultasi')),
                                        PopupMenuItem(
                                            value: 'nonaktif',
                                            child: Text(
                                                pasien.status == 'Nonaktif'
                                                    ? 'Aktifkan Pasien'
                                                    : 'Nonaktifkan Pasien')),
                                        const PopupMenuItem(
                                            value: 'hapus',
                                            child: Text('Hapus Data Pasien')),
                                      ],
                                    ),
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            RiwayatPasienPage(pasien: pasien),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                    ),
                  ],
                ),
    );
  }
}
