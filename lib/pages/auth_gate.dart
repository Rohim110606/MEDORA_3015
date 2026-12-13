import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'admin/admin_home_page.dart';
import 'apoteker/apoteker_home_page.dart';
import 'dokter/dokter_home_page.dart';
import 'login_page.dart';
import 'perawat/perawat_home_page.dart';
import 'pasien/pasien_home_page.dart';

/// Gerbang login (Modul 10): belum login -> LoginPage,
/// sudah login -> halaman utama sesuai role.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const LoginPage();
    if (user.isAdmin) return const AdminHomePage();
    if (user.isDokter) return const DokterHomePage();
    if (user.isPerawat) return const PerawatHomePage();
    if (user.isApoteker) return const ApotekerHomePage();
    return const PasienHomePage();
  }
}
