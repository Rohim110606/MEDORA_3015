import 'package:flutter/foundation.dart';

import '../models/rekam_medis.dart';
import '../services/remed_service.dart';

/// State daftar rekam medis yang dipakai bersama beberapa halaman.
class RekamMedisProvider extends ChangeNotifier {
  RekamMedisProvider(this._service);
  final RemedService _service;

  List<RekamMedis> _items = [];
  bool _loading = false;
  String? _error;

  List<RekamMedis> get items => _items;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> muatSemua() async {
    _loading = true;
    notifyListeners();
    try {
      _items = await _service.fetchRekamMedis();
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> muatPerPasien(int pasienId) async {
    _loading = true;
    notifyListeners();
    try {
      _items = await _service.fetchRiwayatPasien(pasienId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }
}
