import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/akun_database.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../services/remed_service.dart';
import '../../widgets/identity_footer.dart';
import '../../widgets/tampilan_list_grid.dart';

/// Manajemen pengguna oleh admin: mengatur status akun, hak akses
/// (peran), dan password. Membuat akun dokter/perawat/pasien lewat
/// Menu Utama Admin.
class ManajemenPenggunaPage extends StatefulWidget {
  const ManajemenPenggunaPage({super.key});

  @override
  State<ManajemenPenggunaPage> createState() => _ManajemenPenggunaPageState();
}

class _ManajemenPenggunaPageState extends State<ManajemenPenggunaPage> {
  late Future<List<AppUser>> _future;
  String _filter = 'Semua';

  @override
  void initState() {
    super.initState();
    _future = _muat();
  }

  Future<List<AppUser>> _muat() async {
    final service = context.read<RemedService>();
    var api = <AppUser>[];
    try {
      api = await service.fetchUsers();
    } catch (_) {}
    try {
      final perawat = await service.fetchPerawat();
      final emails = api.map((e) => e.email).toSet();
      api = [...api, ...perawat.where((e) => !emails.contains(e.email))];
    } catch (_) {}
    final lokal = await AkunDatabase().tampilSemua();
    final emailsLokal = lokal.map((e) => e.email).toSet();
    // Akun pasien yang datanya sudah dihapus admin ditandai
    // 'Dihapus': tidak ditampilkan di Manajemen Pengguna.
    return [...lokal, ...api.where((e) => !emailsLokal.contains(e.email))]
        .where((e) => e.status != 'Dihapus')
        .toList();
  }

  Future<void> _atur(AppUser user) async {
    var role = user.role;
    var status = user.status;
    var passwordTersimpan = user.password;
    var passwordTerlihat = false;
    final passwordBaru = TextEditingController();
    final hasil = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: Text(user.namaTampil),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: [
                Text(user.email),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: role,
                  decoration: const InputDecoration(
                      labelText: 'Hak Akses (Peran)',
                      border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                    DropdownMenuItem(value: 'dokter', child: Text('Dokter')),
                    DropdownMenuItem(value: 'perawat', child: Text('Perawat')),
                    DropdownMenuItem(
                        value: 'apoteker', child: Text('Apoteker')),
                    DropdownMenuItem(value: 'pasien', child: Text('Pasien')),
                  ],
                  onChanged: (v) => setStateDialog(() => role = v ?? role),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(
                      labelText: 'Status Akun', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'Aktif', child: Text('Aktif')),
                    DropdownMenuItem(
                        value: 'Nonaktif', child: Text('Nonaktif')),
                  ],
                  onChanged: (v) => setStateDialog(() => status = v ?? status),
                ),
                const SizedBox(height: 20),
                const Text('Password',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (passwordTersimpan.isNotEmpty)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                            passwordTerlihat ? passwordTersimpan : '••••••••'),
                      ),
                      IconButton(
                        icon: Icon(passwordTerlihat
                            ? Icons.visibility_off
                            : Icons.visibility),
                        tooltip: passwordTerlihat
                            ? 'Sembunyikan password'
                            : 'Lihat password',
                        onPressed: () => setStateDialog(
                            () => passwordTerlihat = !passwordTerlihat),
                      ),
                    ],
                  )
                else
                  const Text(
                      'Tidak tersimpan. Password akun Firebase tidak bisa '
                      'dilihat; kirim email reset di bawah.'),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final auth = context.read<AuthProvider>();
                    final ok = await auth.resetPassword(user.email);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(ok
                            ? 'Email reset password terkirim ke ${user.email}'
                            : auth.error ??
                                'Gagal mengirim email reset password')));
                  },
                  icon: const Icon(Icons.mark_email_read_outlined),
                  label: const Text('Kirim Email Reset Password'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passwordBaru,
                  obscureText: true,
                  decoration: const InputDecoration(
                      labelText: 'Password Sementara Baru',
                      border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () async {
                    final baru = passwordBaru.text.trim();
                    if (baru.length < 6) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content:
                              Text('Password sementara minimal 6 karakter')));
                      return;
                    }
                    await AkunDatabase().simpan(user.copyWith(
                        role: role, status: status, password: baru));
                    setStateDialog(() {
                      passwordTersimpan = baru;
                      passwordTerlihat = true;
                      passwordBaru.clear();
                    });
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(
                            'Password sementara ${user.namaTampil} diatur ulang. '
                            'Untuk akun Firebase, user tetap memakai email '
                            'reset untuk mengganti password loginnya.')));
                  },
                  icon: const Icon(Icons.lock_reset),
                  label: const Text('Atur Ulang Password'),
                ),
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
        ),
      ),
    );
    passwordBaru.dispose();
    if (hasil == true) {
      await AkunDatabase().simpan(user.copyWith(
          role: role, status: status, password: passwordTersimpan));
      if (mounted) {
        setState(() {
          _future = _muat();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(
        title: const Text('Manajemen Pengguna'),
        actions: const [TombolListGrid()],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Row(
              children:
                  ['Semua', 'admin', 'dokter', 'perawat', 'apoteker', 'pasien']
                      .map((r) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(r),
                              selected: _filter == r,
                              onSelected: (_) => setState(() => _filter = r),
                            ),
                          ))
                      .toList(),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<AppUser>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final users = (snapshot.data ?? [])
                    .where((u) => _filter == 'Semua' || u.role == _filter)
                    .toList();
                if (users.isEmpty) {
                  return const KeadaanKosong(
                    icon: Icons.manage_accounts_outlined,
                    judul: 'Belum ada pengguna pada filter ini',
                    keterangan: 'Ganti filter peran.',
                  );
                }
                return DaftarListGrid(
                  itemCount: users.length,
                  itemBuilder: (context, i) {
                    final u = users[i];
                    final detail = [
                      u.role,
                      if (u.spesialisasi.isNotEmpty) u.spesialisasi,
                      if (u.unit.isNotEmpty) u.unit,
                      u.status,
                    ].join(' • ');
                    return KartuInfo(
                      icon: Icons.person,
                      judul: u.namaTampil,
                      subjudul: u.email,
                      chip: detail,
                      onTap: () => _atur(u),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
