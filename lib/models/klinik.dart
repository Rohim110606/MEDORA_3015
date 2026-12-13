// Model data klinik pendukung lima peran REMED 3015:
// poli, ruangan, jadwal dokter, stok obat, catatan keperawatan
// (tanda vital + tindakan perawat), hasil laboratorium, dan
// notifikasi pasien. Semua punya fromJson/toJson (Modul 8).

int _id(Map<String, dynamic> j) => (j['id'] as num?)?.toInt() ?? 0;
String _s(Map<String, dynamic> j, String k) => j[k] as String? ?? '';

class Poli {
  const Poli({required this.id, required this.nama, this.keterangan = ''});
  final int id;
  final String nama;
  final String keterangan;
  factory Poli.fromJson(Map<String, dynamic> j) =>
      Poli(id: _id(j), nama: _s(j, 'nama'), keterangan: _s(j, 'keterangan'));
  Map<String, dynamic> toJson() =>
      {'id': id, 'nama': nama, 'keterangan': keterangan};
  Poli copyWith({String? nama, String? keterangan}) => Poli(
      id: id,
      nama: nama ?? this.nama,
      keterangan: keterangan ?? this.keterangan);
}

class Ruangan {
  const Ruangan(
      {required this.id,
      required this.nama,
      this.poli = '',
      this.kapasitas = ''});
  final int id;
  final String nama;
  final String poli;
  final String kapasitas;
  factory Ruangan.fromJson(Map<String, dynamic> j) => Ruangan(
      id: _id(j),
      nama: _s(j, 'nama'),
      poli: _s(j, 'poli'),
      kapasitas: _s(j, 'kapasitas'));
  Map<String, dynamic> toJson() =>
      {'id': id, 'nama': nama, 'poli': poli, 'kapasitas': kapasitas};
  Ruangan copyWith({String? nama, String? poli, String? kapasitas}) => Ruangan(
      id: id,
      nama: nama ?? this.nama,
      poli: poli ?? this.poli,
      kapasitas: kapasitas ?? this.kapasitas);
}

class JadwalDokter {
  const JadwalDokter({
    required this.id,
    required this.namaDokter,
    this.spesialisasi = '',
    this.poli = '',
    this.ruangan = '',
    this.hari = '',
    this.jam = '',
  });
  final int id;
  final String namaDokter;
  final String spesialisasi;
  final String poli;
  final String ruangan;
  final String hari;
  final String jam;
  factory JadwalDokter.fromJson(Map<String, dynamic> j) => JadwalDokter(
        id: _id(j),
        namaDokter: _s(j, 'nama_dokter'),
        spesialisasi: _s(j, 'spesialisasi'),
        poli: _s(j, 'poli'),
        ruangan: _s(j, 'ruangan'),
        hari: _s(j, 'hari'),
        jam: _s(j, 'jam'),
      );
  Map<String, dynamic> toJson() => {
        'id': id,
        'nama_dokter': namaDokter,
        'spesialisasi': spesialisasi,
        'poli': poli,
        'ruangan': ruangan,
        'hari': hari,
        'jam': jam,
      };
  JadwalDokter copyWith(
          {String? namaDokter,
          String? spesialisasi,
          String? poli,
          String? ruangan,
          String? hari,
          String? jam}) =>
      JadwalDokter(
        id: id,
        namaDokter: namaDokter ?? this.namaDokter,
        spesialisasi: spesialisasi ?? this.spesialisasi,
        poli: poli ?? this.poli,
        ruangan: ruangan ?? this.ruangan,
        hari: hari ?? this.hari,
        jam: jam ?? this.jam,
      );
}

/// Stok obat yang dikelola apoteker.
class Obat {
  const Obat({
    required this.id,
    required this.nama,
    this.satuan = 'tablet',
    this.stok = 0,
    this.stokMinimum = 10,
    this.tanggalKedaluwarsa = '',
    this.keterangan = '',
  });
  final int id;
  final String nama;
  final String satuan;
  final int stok;
  final int stokMinimum;
  final String tanggalKedaluwarsa;
  final String keterangan;

  bool get stokMenipis => stok <= stokMinimum;
  bool get kedaluwarsa {
    final t = DateTime.tryParse(tanggalKedaluwarsa);
    return t != null && t.isBefore(DateTime.now());
  }

  factory Obat.fromJson(Map<String, dynamic> j) => Obat(
        id: _id(j),
        nama: _s(j, 'nama'),
        satuan: _s(j, 'satuan').isEmpty ? 'tablet' : _s(j, 'satuan'),
        stok: (j['stok'] as num?)?.toInt() ?? 0,
        stokMinimum: (j['stok_minimum'] as num?)?.toInt() ?? 10,
        tanggalKedaluwarsa: _s(j, 'tanggal_kedaluwarsa'),
        keterangan: _s(j, 'keterangan'),
      );
  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'satuan': satuan,
        'stok': stok,
        'stok_minimum': stokMinimum,
        'tanggal_kedaluwarsa': tanggalKedaluwarsa,
        'keterangan': keterangan,
      };
  Obat copyWith(
          {String? nama,
          String? satuan,
          int? stok,
          int? stokMinimum,
          String? tanggalKedaluwarsa,
          String? keterangan}) =>
      Obat(
        id: id,
        nama: nama ?? this.nama,
        satuan: satuan ?? this.satuan,
        stok: stok ?? this.stok,
        stokMinimum: stokMinimum ?? this.stokMinimum,
        tanggalKedaluwarsa: tanggalKedaluwarsa ?? this.tanggalKedaluwarsa,
        keterangan: keterangan ?? this.keterangan,
      );
}

/// Catatan keperawatan: tanda vital, keluhan, tindakan, pemberian
/// obat, perkembangan, instruksi dokter, dan laporan perubahan.
/// Ditulis perawat, dibaca dokter (hasil pemeriksaan perawat) dan
/// pasien (riwayat pemeriksaan miliknya).
class CatatanKeperawatan {
  const CatatanKeperawatan({
    required this.id,
    required this.pasienId,
    required this.namaPasien,
    this.noRm = '',
    this.namaPerawat = '',
    this.waktu = '',
    this.tekananDarah = '',
    this.suhuTubuh = '',
    this.denyutJantung = '',
    this.saturasiOksigen = '',
    this.keluhan = '',
    this.tindakan = '',
    this.pemberianObat = '',
    this.perkembangan = '',
    this.instruksiDokter = '',
    this.laporanPerubahan = '',
  });
  final int id;
  final int pasienId;
  final String namaPasien;
  final String noRm;
  final String namaPerawat;
  final String waktu;
  final String tekananDarah;
  final String suhuTubuh;
  final String denyutJantung;
  final String saturasiOksigen;
  final String keluhan;
  final String tindakan;
  final String pemberianObat;
  final String perkembangan;
  final String instruksiDokter;
  final String laporanPerubahan;

  String get tandaVitalRingkas => [
        if (tekananDarah.isNotEmpty) 'TD $tekananDarah',
        if (suhuTubuh.isNotEmpty) 'Suhu $suhuTubuh',
        if (denyutJantung.isNotEmpty) 'Nadi $denyutJantung',
        if (saturasiOksigen.isNotEmpty) 'SpO2 $saturasiOksigen',
      ].join(' • ');

  factory CatatanKeperawatan.fromJson(Map<String, dynamic> j) =>
      CatatanKeperawatan(
        id: _id(j),
        pasienId: (j['pasien_id'] as num?)?.toInt() ?? 0,
        namaPasien: _s(j, 'nama_pasien'),
        noRm: _s(j, 'no_rm'),
        namaPerawat: _s(j, 'nama_perawat'),
        waktu: _s(j, 'waktu'),
        tekananDarah: _s(j, 'tekanan_darah'),
        suhuTubuh: _s(j, 'suhu_tubuh'),
        denyutJantung: _s(j, 'denyut_jantung'),
        saturasiOksigen: _s(j, 'saturasi_oksigen'),
        keluhan: _s(j, 'keluhan'),
        tindakan: _s(j, 'tindakan'),
        pemberianObat: _s(j, 'pemberian_obat'),
        perkembangan: _s(j, 'perkembangan'),
        instruksiDokter: _s(j, 'instruksi_dokter'),
        laporanPerubahan: _s(j, 'laporan_perubahan'),
      );
  Map<String, dynamic> toJson() => {
        'id': id,
        'pasien_id': pasienId,
        'nama_pasien': namaPasien,
        'no_rm': noRm,
        'nama_perawat': namaPerawat,
        'waktu': waktu,
        'tekanan_darah': tekananDarah,
        'suhu_tubuh': suhuTubuh,
        'denyut_jantung': denyutJantung,
        'saturasi_oksigen': saturasiOksigen,
        'keluhan': keluhan,
        'tindakan': tindakan,
        'pemberian_obat': pemberianObat,
        'perkembangan': perkembangan,
        'instruksi_dokter': instruksiDokter,
        'laporan_perubahan': laporanPerubahan,
      };
}

/// Hasil laboratorium / pemeriksaan penunjang pasien.
class HasilLab {
  const HasilLab({
    required this.id,
    required this.pasienId,
    required this.namaPasien,
    this.noRm = '',
    this.namaPemeriksaan = '',
    this.hasil = '',
    this.nilaiRujukan = '',
    this.tanggal = '',
    this.status = 'Selesai',
    this.dimintaOleh = '',
  });
  final int id;
  final int pasienId;
  final String namaPasien;
  final String noRm;
  final String namaPemeriksaan;
  final String hasil;
  final String nilaiRujukan;
  final String tanggal;

  /// 'Diminta' | 'Diproses' | 'Selesai'
  final String status;
  final String dimintaOleh;

  factory HasilLab.fromJson(Map<String, dynamic> j) => HasilLab(
        id: _id(j),
        pasienId: (j['pasien_id'] as num?)?.toInt() ?? 0,
        namaPasien: _s(j, 'nama_pasien'),
        noRm: _s(j, 'no_rm'),
        namaPemeriksaan: _s(j, 'nama_pemeriksaan'),
        hasil: _s(j, 'hasil'),
        nilaiRujukan: _s(j, 'nilai_rujukan'),
        tanggal: _s(j, 'tanggal'),
        status: _s(j, 'status').isEmpty ? 'Selesai' : _s(j, 'status'),
        dimintaOleh: _s(j, 'diminta_oleh'),
      );
  Map<String, dynamic> toJson() => {
        'id': id,
        'pasien_id': pasienId,
        'nama_pasien': namaPasien,
        'no_rm': noRm,
        'nama_pemeriksaan': namaPemeriksaan,
        'hasil': hasil,
        'nilai_rujukan': nilaiRujukan,
        'tanggal': tanggal,
        'status': status,
        'diminta_oleh': dimintaOleh,
      };
  HasilLab copyWith({String? hasil, String? status, String? tanggal}) =>
      HasilLab(
        id: id,
        pasienId: pasienId,
        namaPasien: namaPasien,
        noRm: noRm,
        namaPemeriksaan: namaPemeriksaan,
        hasil: hasil ?? this.hasil,
        nilaiRujukan: nilaiRujukan,
        tanggal: tanggal ?? this.tanggal,
        status: status ?? this.status,
        dimintaOleh: dimintaOleh,
      );
}

/// Notifikasi pemeriksaan untuk pasien.
class NotifikasiPasien {
  const NotifikasiPasien({
    required this.id,
    required this.pasienId,
    required this.judul,
    this.isi = '',
    this.tanggal = '',
  });
  final int id;
  final int pasienId;
  final String judul;
  final String isi;
  final String tanggal;
  factory NotifikasiPasien.fromJson(Map<String, dynamic> j) => NotifikasiPasien(
        id: _id(j),
        pasienId: (j['pasien_id'] as num?)?.toInt() ?? 0,
        judul: _s(j, 'judul'),
        isi: _s(j, 'isi'),
        tanggal: _s(j, 'tanggal'),
      );
  Map<String, dynamic> toJson() => {
        'id': id,
        'pasien_id': pasienId,
        'judul': judul,
        'isi': isi,
        'tanggal': tanggal,
      };
}

/// Pendaftaran konsultasi satu pasien: tujuan (poli, dokter,
/// perawat, ruangan) dan waktu berlakunya (tanggal + jam).
/// Ditambah admin dari Manajemen Data Pasien; setiap konsultasi
/// adalah data baru, yang lama tidak tertimpa. Status:
/// 'Menunggu' -> 'Selesai' (dokter sudah mencatat pemeriksaan)
/// atau 'Dibatalkan'.
class Konsultasi {
  const Konsultasi({
    required this.id,
    required this.pasienId,
    this.namaPasien = '',
    this.noRm = '',
    this.poli = '',
    this.namaDokter = '',
    this.namaPerawat = '',
    this.ruangan = '',
    this.tanggal = '',
    this.jam = '',
    this.keluhan = '',
    this.status = 'Menunggu',
    this.dibuatPada = '',
  });
  final int id;
  final int pasienId;
  final String namaPasien;
  final String noRm;

  /// Tujuan pendaftaran konsultasi.
  final String poli;
  final String namaDokter;
  final String namaPerawat;
  final String ruangan;

  /// Waktu konsultasi berlangsung: tanggal 'yyyy-MM-dd', jam 'HH:mm'.
  final String tanggal;
  final String jam;
  final String keluhan;
  final String status;
  final String dibuatPada;

  String get waktu => [tanggal, jam].where((e) => e.isNotEmpty).join(' ');
  String get tujuan => [
        poli,
        if (namaDokter.isNotEmpty) 'dr. $namaDokter',
        ruangan,
      ].where((e) => e.isNotEmpty).join(' • ');

  factory Konsultasi.fromJson(Map<String, dynamic> j) => Konsultasi(
        id: _id(j),
        pasienId: (j['pasien_id'] as num?)?.toInt() ?? 0,
        namaPasien: _s(j, 'nama_pasien'),
        noRm: _s(j, 'no_rm'),
        poli: _s(j, 'poli'),
        namaDokter: _s(j, 'nama_dokter'),
        namaPerawat: _s(j, 'nama_perawat'),
        ruangan: _s(j, 'ruangan'),
        tanggal: _s(j, 'tanggal'),
        jam: _s(j, 'jam'),
        keluhan: _s(j, 'keluhan'),
        status: _s(j, 'status').isEmpty ? 'Menunggu' : _s(j, 'status'),
        dibuatPada: _s(j, 'dibuat_pada'),
      );
  Map<String, dynamic> toJson() => {
        'id': id,
        'pasien_id': pasienId,
        'nama_pasien': namaPasien,
        'no_rm': noRm,
        'poli': poli,
        'nama_dokter': namaDokter,
        'nama_perawat': namaPerawat,
        'ruangan': ruangan,
        'tanggal': tanggal,
        'jam': jam,
        'keluhan': keluhan,
        'status': status,
        'dibuat_pada': dibuatPada,
      };
  Konsultasi copyWith({String? status}) => Konsultasi(
        id: id,
        pasienId: pasienId,
        namaPasien: namaPasien,
        noRm: noRm,
        poli: poli,
        namaDokter: namaDokter,
        namaPerawat: namaPerawat,
        ruangan: ruangan,
        tanggal: tanggal,
        jam: jam,
        keluhan: keluhan,
        status: status ?? this.status,
        dibuatPada: dibuatPada,
      );
}
