import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/foto_profil.dart';
import '../widgets/identity_footer.dart';
import '../widgets/tampilan_list_grid.dart';

/// Halaman pengaturan & profil (W1).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      bottomNavigationBar: const IdentityFooter(),
      appBar: AppBar(title: const Text('Pengaturan & Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const KepalaBagian(
            icon: Icons.settings,
            judul: 'Pengaturan & Profil',
            keterangan: 'Profil dan tampilan.',
          ),
          const JudulBagian(
            judul: 'Profil Saya',
          ),
          if (user != null)
            KartuInfo(
              icon: Icons.person,
              judul: user.namaTampil,
              subjudul: user.email,
              chip: user.role,
              ikonWidget: FotoProfil(url: user.foto),
            ),
          const JudulBagian(
            judul: 'Tampilan Aplikasi',
          ),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Mode Gelap'),
                  subtitle: const Text('Gelap / terang'),
                  value: settings.isDark,
                  onChanged: settings.setDark,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.grid_view),
                  title: const Text('Tampilan Grid'),
                  subtitle: const Text('Grid / list'),
                  value: settings.isGrid,
                  onChanged: settings.setGrid,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
