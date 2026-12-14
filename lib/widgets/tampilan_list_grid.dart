import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';

/// Komponen tampilan list/grid REMED 3015 (pola ResepKu, Modul 6).
///
/// Satu pilihan tampilan dipakai bersama di semua bagian aplikasi:
/// tombol ikon di kanan atas AppBar ([TombolListGrid]) mengganti
/// grid <-> list, dan pilihan itu tersimpan di HP lewat
/// [SettingsProvider] (SharedPreferences, Modul 9), jadi semua
/// halaman menu dan daftar data berubah bersamaan.

/// Tombol ganti tampilan grid/list untuk AppBar.
///
/// Ikon yang tampil adalah tampilan tujuan: saat sedang grid,
/// ikonnya daftar (list); saat sedang list, ikonnya kotak (grid),
/// sama seperti ResepKu.
class TombolListGrid extends StatelessWidget {
  const TombolListGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final grid = settings.isGrid;
    return IconButton(
      tooltip: grid ? 'Tampilan list' : 'Tampilan grid',
      icon: Icon(grid ? Icons.view_list : Icons.grid_view),
      onPressed: () => settings.setGrid(!grid),
    );
  }
}

/// Kepala halaman: sapaan/judul besar + keterangan fungsi bagian ini,
/// supaya pengguna langsung paham halaman ini untuk apa.
class KepalaBagian extends StatelessWidget {
  const KepalaBagian({
    super.key,
    required this.icon,
    required this.judul,
    required this.keterangan,
    this.ikonWidget,
  });

  final IconData icon;
  final String judul;
  final String keterangan;

  /// Pengganti ikon bila perlu widget khusus (misalnya Hero).
  final Widget? ikonWidget;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Animasi implicit (W6, selain Hero): kepala halaman muncul
    // memudar sambil naik halus setiap dashboard dibuka.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOut,
      builder: (context, nilai, child) => Opacity(
        opacity: nilai,
        child: Transform.translate(
          offset: Offset(0, (1 - nilai) * 12),
          child: child,
        ),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [scheme.primary, scheme.tertiary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.onPrimary.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(16),
              ),
              child:
                  ikonWidget ?? Icon(icon, color: scheme.onPrimary, size: 30),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    keterangan,
                    style: TextStyle(
                        color: scheme.onPrimary.withValues(alpha: 0.92)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Judul kelompok menu/daftar.
class JudulBagian extends StatelessWidget {
  const JudulBagian({super.key, required this.judul});

  final String judul;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Text(judul,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold)),
    );
  }
}

const _palet = <Color>[
  Color(0xFF0F766E), // teal
  Color(0xFF2563EB), // biru
  Color(0xFF7C3AED), // ungu
  Color(0xFFDB2777), // pink
  Color(0xFFEA580C), // oranye
  Color(0xFF0891B2), // cyan
  Color(0xFF65A30D), // hijau
  Color(0xFFB45309), // cokelat
];

/// Kartu satu item menu/data.
///
/// Di tampilan list bentuknya baris mendatar (ikon kiri, judul dan
/// keterangan fungsi di tengah, aksi di kanan) seperti daftar
/// ResepKu. Di tampilan grid bentuknya kartu tegak dua kolom
/// (ikon di atas, judul, lalu keterangan) seperti grid ResepKu.
/// Bentuknya mengikuti [SettingsProvider.isGrid] secara otomatis.
class KartuInfo extends StatelessWidget {
  const KartuInfo({
    super.key,
    required this.icon,
    required this.judul,
    required this.subjudul,
    this.onTap,
    this.trailing,
    this.chip,
    this.warna,
    this.ikonWidget,
  });

  final IconData icon;
  final String judul;

  /// Keterangan fungsi/isi item, selalu ditampilkan agar pengguna
  /// paham kartu ini untuk apa sebelum menekannya.
  final String subjudul;
  final VoidCallback? onTap;

  /// Aksi di kanan kartu (menu titik tiga, tombol hapus, dst).
  final Widget? trailing;

  /// Label status kecil, misalnya status resep atau status akun.
  final String? chip;
  final Color? warna;

  /// Pengganti ikon bila perlu widget khusus (misalnya Hero).
  final Widget? ikonWidget;

  Color get _warna => warna ?? _palet[judul.hashCode.abs() % _palet.length];

  Widget _ikon(BuildContext context, double ukuran) {
    if (ikonWidget != null) return ikonWidget!;
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        color: _warna.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(ukuran * 0.32),
      ),
      child: Icon(icon, color: _warna, size: ukuran * 0.55),
    );
  }

  Widget _chip(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _warna.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        chip!,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style:
            TextStyle(color: _warna, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final grid = context.watch<SettingsProvider>().isGrid;
    final theme = Theme.of(context);
    final judulWidget = Text(
      judul,
      maxLines: grid ? 2 : 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.titleSmall
          ?.copyWith(fontWeight: FontWeight.bold, fontSize: grid ? 15 : 16),
    );
    final subWidget = Text(
      subjudul,
      maxLines: grid ? 4 : 3,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 13),
    );

    // Kartu grid di dalam sel grid tingginya terbatas (keterangan
    // mengisi sisa ruang); kartu yang berdiri sendiri di kolom
    // halaman tingginya mengikuti isi.
    final isi = grid
        ? LayoutBuilder(
            builder: (context, batas) => Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: batas.hasBoundedHeight
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      _ikon(context, 46),
                      const Spacer(),
                      if (trailing != null)
                        trailing!
                      else if (onTap != null)
                        Icon(Icons.arrow_outward,
                            size: 18, color: theme.colorScheme.outline),
                    ],
                  ),
                  const SizedBox(height: 10),
                  judulWidget,
                  const SizedBox(height: 4),
                  if (batas.hasBoundedHeight)
                    Expanded(child: subWidget)
                  else
                    subWidget,
                  if (chip != null) ...[
                    const SizedBox(height: 6),
                    _chip(context),
                  ],
                ],
              ),
            ),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                _ikon(context, 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      judulWidget,
                      const SizedBox(height: 3),
                      subWidget,
                      if (chip != null) ...[
                        const SizedBox(height: 6),
                        _chip(context),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (trailing != null)
                  trailing!
                else if (onTap != null)
                  Icon(Icons.chevron_right, color: theme.colorScheme.outline),
              ],
            ),
          );

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(onTap: onTap, child: isi),
    );
  }
}

/// Susunan anak-anak [KartuInfo] di dalam halaman yang sudah bisa
/// di-scroll (dashboard): grid dua kolom atau list satu kolom,
/// mengikuti pilihan tampilan pengguna.
class GridAtauList extends StatelessWidget {
  const GridAtauList({
    super.key,
    required this.children,
    this.tinggiGrid = 196,
  });

  final List<Widget> children;

  /// Tinggi tiap kartu pada tampilan grid.
  final double tinggiGrid;

  @override
  Widget build(BuildContext context) {
    final grid = context.watch<SettingsProvider>().isGrid;
    if (!grid) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            children[i],
          ],
        ],
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: tinggiGrid,
      ),
      itemCount: children.length,
      itemBuilder: (context, i) => children[i],
    );
  }
}

/// Daftar data panjang yang bisa di-scroll sendiri: grid dua kolom
/// atau list satu kolom, mengikuti pilihan tampilan pengguna.
class DaftarListGrid extends StatelessWidget {
  const DaftarListGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.padding = const EdgeInsets.all(12),
    this.tinggiGrid = 210,
  });

  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final EdgeInsets padding;
  final double tinggiGrid;

  @override
  Widget build(BuildContext context) {
    final grid = context.watch<SettingsProvider>().isGrid;
    if (grid) {
      return GridView.builder(
        padding: padding,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: tinggiGrid,
        ),
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      );
    }
    return ListView.separated(
      padding: padding,
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: itemBuilder,
    );
  }
}

/// Tampilan daftar kosong yang menjelaskan kenapa kosong dan
/// langkah berikutnya, bukan sekadar teks polos di tengah layar.
class KeadaanKosong extends StatelessWidget {
  const KeadaanKosong({
    super.key,
    required this.icon,
    required this.judul,
    required this.keterangan,
    this.ikonWidget,
  });

  final IconData icon;
  final String judul;
  final String keterangan;

  /// Pengganti ikon bila perlu widget khusus (misalnya Hero).
  final Widget? ikonWidget;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: 16),
            Text(judul,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(keterangan,
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
