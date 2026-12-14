/// Model pengguna aplikasi REMED (Modul 8: fromJson / toJson).
class AppUser {
  const AppUser({
    required this.id,
    required this.nama,
    required this.email,
    required this.password,
    required this.role,
    this.foto = '',
    this.telepon = '',
    this.spesialisasi = '',
    this.unit = '',
    this.status = 'Aktif',
  });

  final int id;
  final String nama;
  final String email;
  final String password;

  /// 'admin' | 'dokter' | 'perawat' | 'apoteker' | 'pasien'
  final String role;
  final String foto;
  final String telepon;

  /// Khusus dokter: bidang spesialisasinya.
  final String spesialisasi;

  /// Khusus perawat: unit/ruangan tugasnya.
  final String unit;

  /// 'Aktif' | 'Nonaktif' | 'Dihapus' — diatur admin. Status
  /// 'Dihapus' adalah penanda akun pasien yang datanya dihapus
  /// admin: tidak tampil di Manajemen Pengguna dan tidak bisa
  /// masuk, tetapi emailnya tetap satu akun bila diaktifkan lagi.
  final String status;
  bool get aktif => status == 'Aktif';

  /// Nama yang ditampilkan di aplikasi: nama lama yang masih
  /// memuat REMED ditampilkan sebagai MEDORA.
  String get namaTampil => nama.replaceAll('REMED', 'MEDORA');

  bool get isAdmin => role == 'admin';
  bool get isDokter => role == 'dokter';
  bool get isPasien => role == 'pasien';
  bool get isApoteker => role == 'apoteker';
  bool get isPerawat => role == 'perawat';

  AppUser copyWith(
      {String? nama,
      String? role,
      String? spesialisasi,
      String? unit,
      String? status,
      String? telepon,
      String? password}) {
    return AppUser(
      id: id,
      nama: nama ?? this.nama,
      email: email,
      password: password ?? this.password,
      role: role ?? this.role,
      foto: foto,
      telepon: telepon ?? this.telepon,
      spesialisasi: spesialisasi ?? this.spesialisasi,
      unit: unit ?? this.unit,
      status: status ?? this.status,
    );
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nama: json['nama'] as String? ?? '',
      email: json['email'] as String? ?? '',
      password: json['password'] as String? ?? '',
      role: json['role'] as String? ?? 'pasien',
      foto: json['foto'] as String? ?? '',
      telepon: json['telepon'] as String? ?? '',
      spesialisasi: json['spesialisasi'] as String? ?? '',
      unit: json['unit'] as String? ?? '',
      status: json['status'] as String? ?? 'Aktif',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'email': email,
        'password': password,
        'role': role,
        'foto': foto,
        'telepon': telepon,
        'spesialisasi': spesialisasi,
        'unit': unit,
        'status': status,
      };
}
