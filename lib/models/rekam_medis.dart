/// Model rekam medis beserta detail penyakitnya.
/// Inilah data yang dilihat pasien pada halaman detail (read-only).
class Penyakit {
  const Penyakit({
    required this.nama,
    this.kategori = '',
    this.deskripsi = '',
    this.penyebab = '',
    this.gejala = const [],
    this.komplikasi = '',
  });

  final String nama;
  final String kategori;
  final String deskripsi;
  final String penyebab;
  final List<String> gejala;
  final String komplikasi;

  factory Penyakit.fromJson(Map<String, dynamic> json) {
    return Penyakit(
      nama: json['nama'] as String? ?? '',
      kategori: json['kategori'] as String? ?? '',
      deskripsi: json['deskripsi'] as String? ?? '',
      penyebab: json['penyebab'] as String? ?? '',
      gejala: (json['gejala'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      komplikasi: json['komplikasi'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'kategori': kategori,
        'deskripsi': deskripsi,
        'penyebab': penyebab,
        'gejala': gejala,
        'komplikasi': komplikasi,
      };
}

class ResepObat {
  const ResepObat(
      {required this.namaObat,
      this.dosis = '',
      this.aturan = '',
      this.jumlah = ''});

  final String namaObat;
  final String dosis;
  final String aturan;
  final String jumlah;

  factory ResepObat.fromJson(Map<String, dynamic> json) {
    return ResepObat(
      namaObat: json['nama_obat'] as String? ?? '',
      dosis: json['dosis'] as String? ?? '',
      aturan: json['aturan'] as String? ?? '',
      jumlah: json['jumlah'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'nama_obat': namaObat,
        'dosis': dosis,
        'aturan': aturan,
        'jumlah': jumlah,
      };
}

class RekamMedis {
  const RekamMedis({
    required this.id,
    required this.pasienId,
    required this.dokterId,
    required this.namaPasien,
    required this.namaDokter,
    required this.tanggalKunjungan,
    required this.keluhan,
    required this.diagnosa,
    required this.penyakit,
    this.kodeIcd10 = '',
    this.tandaVital = const {},
    this.tindakan = '',
    this.resep = const [],
    this.catatanDokter = '',
    this.status = 'Selesai',
    this.noRm = '',
    this.statusResep = 'Menunggu Verifikasi',
    this.spesialisasiDokter = '',
    this.poli = '',
    this.ruangan = '',
    this.rencanaPengobatan = '',
    this.catatanKonsultasi = '',
    this.permintaanLab = '',
    this.hasilLab = '',
    this.tindakLanjut = '',
    this.koreksiDiagnosis = const [],
    this.verifikasiResep = '',
    this.catatanVerifikasi = '',
    this.penyerahanObat = '',
  });

  final int id;
  final int pasienId;
  final int dokterId;
  final String namaPasien;
  final String namaDokter;
  final String tanggalKunjungan;
  final String keluhan;
  final String diagnosa;
  final String kodeIcd10;
  final Penyakit penyakit;
  final Map<String, dynamic> tandaVital;
  final String tindakan;
  final List<ResepObat> resep;
  final String catatanDokter;
  final String status;

  /// Nomor rekam medis pasien (mis. RM-2026-001).
  final String noRm;

  /// Alur resep dokter -> apoteker:
  /// 'Menunggu Verifikasi' | 'Diproses' | 'Diserahkan'
  /// (nilai lama 'Menunggu'/'Disiapkan'/'Selesai' dinormalisasi).
  final String statusResep;
  final String spesialisasiDokter;
  final String poli;
  final String ruangan;
  final String rencanaPengobatan;
  final String catatanKonsultasi;
  final String permintaanLab;
  final String hasilLab;
  final String tindakLanjut;

  /// Riwayat koreksi diagnosis (mekanisme koreksi yang tercatat).
  final List<String> koreksiDiagnosis;

  /// Hasil verifikasi apoteker: '' | 'Terverifikasi' | 'Perlu Konfirmasi Dokter'.
  final String verifikasiResep;
  final String catatanVerifikasi;

  /// Catatan penyerahan obat (jumlah, tanggal, informasi pakai).
  final String penyerahanObat;

  RekamMedis copyWith({
    String? keluhan,
    String? diagnosa,
    String? tindakan,
    List<ResepObat>? resep,
    String? catatanDokter,
    String? status,
    String? statusResep,
    String? namaDokter,
    String? spesialisasiDokter,
    String? poli,
    String? ruangan,
    String? rencanaPengobatan,
    String? catatanKonsultasi,
    String? permintaanLab,
    String? hasilLab,
    String? tindakLanjut,
    List<String>? koreksiDiagnosis,
    String? verifikasiResep,
    String? catatanVerifikasi,
    String? penyerahanObat,
    Map<String, dynamic>? tandaVital,
  }) {
    return RekamMedis(
      id: id,
      pasienId: pasienId,
      dokterId: dokterId,
      namaPasien: namaPasien,
      namaDokter: namaDokter ?? this.namaDokter,
      tanggalKunjungan: tanggalKunjungan,
      keluhan: keluhan ?? this.keluhan,
      diagnosa: diagnosa ?? this.diagnosa,
      kodeIcd10: kodeIcd10,
      penyakit: penyakit,
      tandaVital: tandaVital ?? this.tandaVital,
      tindakan: tindakan ?? this.tindakan,
      resep: resep ?? this.resep,
      catatanDokter: catatanDokter ?? this.catatanDokter,
      status: status ?? this.status,
      noRm: noRm,
      statusResep: statusResep ?? this.statusResep,
      spesialisasiDokter: spesialisasiDokter ?? this.spesialisasiDokter,
      poli: poli ?? this.poli,
      ruangan: ruangan ?? this.ruangan,
      rencanaPengobatan: rencanaPengobatan ?? this.rencanaPengobatan,
      catatanKonsultasi: catatanKonsultasi ?? this.catatanKonsultasi,
      permintaanLab: permintaanLab ?? this.permintaanLab,
      hasilLab: hasilLab ?? this.hasilLab,
      tindakLanjut: tindakLanjut ?? this.tindakLanjut,
      koreksiDiagnosis: koreksiDiagnosis ?? this.koreksiDiagnosis,
      verifikasiResep: verifikasiResep ?? this.verifikasiResep,
      catatanVerifikasi: catatanVerifikasi ?? this.catatanVerifikasi,
      penyerahanObat: penyerahanObat ?? this.penyerahanObat,
    );
  }

  factory RekamMedis.fromJson(Map<String, dynamic> json) {
    return RekamMedis(
      id: (json['id'] as num?)?.toInt() ?? 0,
      pasienId: (json['pasien_id'] as num?)?.toInt() ?? 0,
      dokterId: (json['dokter_id'] as num?)?.toInt() ?? 0,
      namaPasien: json['nama_pasien'] as String? ?? '',
      namaDokter: json['nama_dokter'] as String? ?? '',
      tanggalKunjungan: json['tanggal_kunjungan'] as String? ?? '',
      keluhan: json['keluhan'] as String? ?? '',
      diagnosa: json['diagnosa'] as String? ?? '',
      kodeIcd10: json['kode_icd10'] as String? ?? '',
      penyakit:
          Penyakit.fromJson((json['penyakit'] as Map<String, dynamic>?) ?? {}),
      tandaVital: (json['tanda_vital'] as Map<String, dynamic>?) ?? {},
      tindakan: json['tindakan'] as String? ?? '',
      resep: (json['resep'] as List<dynamic>? ?? [])
          .map((e) => ResepObat.fromJson(e as Map<String, dynamic>))
          .toList(),
      catatanDokter: json['catatan_dokter'] as String? ?? '',
      status: json['status'] as String? ?? 'Selesai',
      noRm: json['no_rm'] as String? ?? '',
      statusResep: normalisasiStatusResep(
          json['status_resep'] as String? ?? 'Menunggu Verifikasi'),
      spesialisasiDokter: json['spesialisasi_dokter'] as String? ?? '',
      poli: json['poli'] as String? ?? '',
      ruangan: json['ruangan'] as String? ?? '',
      rencanaPengobatan: json['rencana_pengobatan'] as String? ?? '',
      catatanKonsultasi: json['catatan_konsultasi'] as String? ?? '',
      permintaanLab: json['permintaan_lab'] as String? ?? '',
      hasilLab: json['hasil_lab'] as String? ?? '',
      tindakLanjut: json['tindak_lanjut'] as String? ?? '',
      koreksiDiagnosis: (json['koreksi_diagnosis'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      verifikasiResep: json['verifikasi_resep'] as String? ?? '',
      catatanVerifikasi: json['catatan_verifikasi'] as String? ?? '',
      penyerahanObat: json['penyerahan_obat'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'pasien_id': pasienId,
        'dokter_id': dokterId,
        'nama_pasien': namaPasien,
        'nama_dokter': namaDokter,
        'tanggal_kunjungan': tanggalKunjungan,
        'keluhan': keluhan,
        'diagnosa': diagnosa,
        'kode_icd10': kodeIcd10,
        'penyakit': penyakit.toJson(),
        'tanda_vital': tandaVital,
        'tindakan': tindakan,
        'resep': resep.map((e) => e.toJson()).toList(),
        'catatan_dokter': catatanDokter,
        'status': status,
        'no_rm': noRm,
        'status_resep': statusResep,
        'spesialisasi_dokter': spesialisasiDokter,
        'poli': poli,
        'ruangan': ruangan,
        'rencana_pengobatan': rencanaPengobatan,
        'catatan_konsultasi': catatanKonsultasi,
        'permintaan_lab': permintaanLab,
        'hasil_lab': hasilLab,
        'tindak_lanjut': tindakLanjut,
        'koreksi_diagnosis': koreksiDiagnosis,
        'verifikasi_resep': verifikasiResep,
        'catatan_verifikasi': catatanVerifikasi,
        'penyerahan_obat': penyerahanObat,
      };
}

/// Menyamakan status resep lama ke alur baru apoteker.
String normalisasiStatusResep(String status) {
  switch (status) {
    case 'Menunggu':
      return 'Menunggu Verifikasi';
    case 'Disiapkan':
      return 'Diproses';
    case 'Selesai':
      return 'Diserahkan';
    default:
      return status;
  }
}
