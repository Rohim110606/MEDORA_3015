class Dokter {
  const Dokter({
    required this.id,
    required this.userId,
    required this.nama,
    required this.spesialisasi,
    this.noStr = '',
    this.jadwal = '',
    this.ruangan = '',
  });

  final int id;
  final int userId;
  final String nama;
  final String spesialisasi;
  final String noStr;
  final String jadwal;
  final String ruangan;

  factory Dokter.fromJson(Map<String, dynamic> json) {
    return Dokter(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      nama: json['nama'] as String? ?? '',
      spesialisasi: json['spesialisasi'] as String? ?? '',
      noStr: json['no_str'] as String? ?? '',
      jadwal: json['jadwal'] as String? ?? '',
      ruangan: json['ruangan'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'nama': nama,
        'spesialisasi': spesialisasi,
        'no_str': noStr,
        'jadwal': jadwal,
        'ruangan': ruangan,
      };
}
