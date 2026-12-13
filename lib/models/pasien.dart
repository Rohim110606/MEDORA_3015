class Pasien {
  const Pasien({
    required this.id,
    required this.userId,
    required this.nama,
    required this.noRm,
    this.nik = '',
    this.tanggalLahir = '',
    this.jenisKelamin = '',
    this.golonganDarah = '',
    this.alamat = '',
    this.telepon = '',
    this.alergi = '',
    this.email = '',
    this.status = 'Aktif',
    this.poli = '',
    this.dokterPenanggung = '',
    this.perawatPenanggung = '',
    this.jadwalKontrol = '',
    this.rawatInap = '',
  });

  final int id;
  final int userId;
  final String nama;
  final String noRm;
  final String nik;
  final String tanggalLahir;
  final String jenisKelamin;
  final String golonganDarah;
  final String alamat;
  final String telepon;
  final String alergi;

  /// Email akun login pasien, penghubung data pasien dengan akunnya.
  final String email;

  /// 'Aktif' | 'Nonaktif' — diatur admin.
  final String status;
  final String poli;
  final String dokterPenanggung;
  final String perawatPenanggung;
  final String jadwalKontrol;

  /// Keterangan rawat inap terakhir, kosong bila rawat jalan.
  final String rawatInap;

  Pasien copyWith(
      {String? nama,
      String? noRm,
      String? nik,
      String? tanggalLahir,
      String? jenisKelamin,
      String? golonganDarah,
      String? alamat,
      String? telepon,
      String? alergi,
      String? status,
      String? poli,
      String? dokterPenanggung,
      String? perawatPenanggung,
      String? jadwalKontrol,
      String? rawatInap}) {
    return Pasien(
      id: id,
      userId: userId,
      nama: nama ?? this.nama,
      noRm: noRm ?? this.noRm,
      nik: nik ?? this.nik,
      tanggalLahir: tanggalLahir ?? this.tanggalLahir,
      jenisKelamin: jenisKelamin ?? this.jenisKelamin,
      golonganDarah: golonganDarah ?? this.golonganDarah,
      alamat: alamat ?? this.alamat,
      telepon: telepon ?? this.telepon,
      alergi: alergi ?? this.alergi,
      email: email,
      status: status ?? this.status,
      poli: poli ?? this.poli,
      dokterPenanggung: dokterPenanggung ?? this.dokterPenanggung,
      perawatPenanggung: perawatPenanggung ?? this.perawatPenanggung,
      jadwalKontrol: jadwalKontrol ?? this.jadwalKontrol,
      rawatInap: rawatInap ?? this.rawatInap,
    );
  }

  factory Pasien.fromJson(Map<String, dynamic> json) {
    return Pasien(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      nama: json['nama'] as String? ?? '',
      noRm: json['no_rm'] as String? ?? '',
      nik: json['nik'] as String? ?? '',
      tanggalLahir: json['tanggal_lahir'] as String? ?? '',
      jenisKelamin: json['jenis_kelamin'] as String? ?? '',
      golonganDarah: json['golongan_darah'] as String? ?? '',
      alamat: json['alamat'] as String? ?? '',
      telepon: json['telepon'] as String? ?? '',
      alergi: json['alergi'] as String? ?? '',
      email: json['email'] as String? ?? '',
      status: json['status'] as String? ?? 'Aktif',
      poli: json['poli'] as String? ?? '',
      dokterPenanggung: json['dokter_penanggung'] as String? ?? '',
      perawatPenanggung: json['perawat_penanggung'] as String? ?? '',
      jadwalKontrol: json['jadwal_kontrol'] as String? ?? '',
      rawatInap: json['rawat_inap'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'nama': nama,
        'no_rm': noRm,
        'nik': nik,
        'tanggal_lahir': tanggalLahir,
        'jenis_kelamin': jenisKelamin,
        'golongan_darah': golonganDarah,
        'alamat': alamat,
        'telepon': telepon,
        'alergi': alergi,
        'email': email,
        'status': status,
        'poli': poli,
        'dokter_penanggung': dokterPenanggung,
        'perawat_penanggung': perawatPenanggung,
        'jadwal_kontrol': jadwalKontrol,
        'rawat_inap': rawatInap,
      };
}
