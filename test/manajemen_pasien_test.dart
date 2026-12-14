import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:remed_3015/data/pasien_database.dart';
import 'package:remed_3015/models/pasien.dart';
import 'package:remed_3015/pages/admin/kelola_pasien_page.dart';
import 'package:remed_3015/providers/pasien_provider.dart';
import 'package:remed_3015/providers/settings_provider.dart';
import 'package:remed_3015/services/remed_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryPasienStore implements PasienStore {
  final _data = <int, Pasien>{};
  @override
  Future<void> tambah(Pasien pasien) async => _data[pasien.id] = pasien;
  @override
  Future<List<Pasien>> tampil() async => _data.values.toList();
  @override
  Future<void> hapus(int id) async => _data.remove(id);
}

void main() {
  testWidgets('Manajemen Data Pasien tanpa tombol Pasien Baru', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final client = MockClient((request) async => http.Response(
          jsonEncode([
            {
              'id': 1,
              'user_id': 5,
              'nama': 'Budi Santoso',
              'no_rm': 'RM-2026-001',
              'status': 'Aktif',
            }
          ]),
          200,
        ));
    final provider =
        PasienProvider(RemedService(client: client), _MemoryPasienStore());
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: provider),
          ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        ],
        child: const MaterialApp(home: KelolaPasienPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.text('Pasien Baru'), findsNothing);
    // Jumlah yang sama dipakai Ringkasan Data admin.
    expect(provider.items.length, 1);
  });
}
