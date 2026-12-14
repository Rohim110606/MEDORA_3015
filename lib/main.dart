import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/akun_database.dart';
import 'data/klinik_database.dart';
import 'data/pasien_database.dart';
import 'data/riwayat_database.dart';
import 'firebase_options.dart';
import 'pages/auth_gate.dart';
import 'providers/auth_provider.dart';
import 'providers/klinik_provider.dart';
import 'providers/pasien_provider.dart';
import 'providers/rekam_medis_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/tersimpan_provider.dart';
import 'services/auth_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/remed_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Pengaturan dibaca sebelum runApp (Modul 9) agar tema pertama sudah benar.
  final prefs = await SharedPreferences.getInstance();
  final remedService = RemedService();

  // W7: Firebase Authentication. Proyek Firebase remed-3015 sudah
  // terhubung lewat `flutterfire configure`, jadi login memakai
  // Firebase. Jika inisialisasi gagal, aplikasi memakai login
  // cadangan dari API agar tetap dapat dijalankan.
  AuthService authService;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    authService = FirebaseAuthService(remedService, AkunDatabase());
  } catch (_) {
    authService = ApiAuthService(remedService, AkunDatabase());
  }

  runApp(
    MultiProvider(
      providers: [
        Provider<RemedService>.value(value: remedService),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authService),
        ),
        ChangeNotifierProvider(
          create: (_) => RekamMedisProvider(remedService),
        ),
        ChangeNotifierProvider(
          create: (_) => PasienProvider(remedService, PasienDatabase()),
        ),
        ChangeNotifierProvider(
          create: (_) => TersimpanProvider(RiwayatDatabase())..muat(),
        ),
        ChangeNotifierProvider(
          create: (_) => KlinikProvider(remedService, KlinikDatabase()),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(prefs),
        ),
      ],
      child: const RemedApp(),
    ),
  );
}

class RemedApp extends StatelessWidget {
  const RemedApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<SettingsProvider>().themeMode;
    return MaterialApp(
      title: 'MEDORA',
      debugShowCheckedModeBanner: false,
      theme: _tema(Brightness.light),
      darkTheme: _tema(Brightness.dark),
      themeMode: themeMode,
      home: const AuthGate(),
    );
  }
}

/// Tema REMED 3015: teal medis dengan kartu membulat dan kolom
/// isian berbingkai lembut, supaya semua halaman (dashboard,
/// daftar grid/list, formulir) tampil seragam dan tidak polos.
ThemeData _tema(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: Colors.teal,
    brightness: brightness,
  );
  final gelap = brightness == Brightness.dark;
  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Poppins',
    useMaterial3: true,
    scaffoldBackgroundColor: gelap ? scheme.surface : const Color(0xFFF2F7F6),
    appBarTheme: AppBarTheme(
      backgroundColor: gelap ? scheme.surface : const Color(0xFFF2F7F6),
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: scheme.onSurface,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  );
}
