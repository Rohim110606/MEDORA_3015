import 'package:flutter/foundation.dart';

import '../data/riwayat_database.dart';
import '../models/rekam_medis.dart';

/// State bersama daftar rekam medis tersimpan lokal (W3 + W5).
/// Dipakai halaman Detail (tombol simpan) dan halaman Tersimpan.
class TersimpanProvider extends ChangeNotifier {
  TersimpanProvider(this._store);
  final RiwayatStore _store;

  List<RekamMedis> _items = [];
  List<RekamMedis> get items => _items;

  bool isTersimpan(int id) => _items.any((e) => e.id == id);

  /// Rekam medis lokal milik satu pasien (dibuat dokter di perangkat ini).
  List<RekamMedis> itemsPerPasien(int pasienId) =>
      _items.where((e) => e.pasienId == pasienId).toList();

  Future<void> muat() async {
    _items = await _store.tampil();
    notifyListeners();
  }

  Future<void> tambah(RekamMedis item) async {
    await _store.tambah(item);
    await muat();
  }

  Future<void> hapus(int id) async {
    await _store.hapus(id);
    await muat();
  }
}
