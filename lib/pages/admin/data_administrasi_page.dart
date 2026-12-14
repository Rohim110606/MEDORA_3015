import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/akun_database.dart';
import '../../models/klinik.dart';
import '../../services/remed_service.dart';
import '../../providers/klinik_provider.dart';
import '../../widgets/identity_footer.dart';
import '../../widgets/menu_peran.dart';
import '../../widgets/tampilan_list_grid.dart';

/// Manajemen data administrasi oleh admin: data poli, jadwal
/// dokter, dan data ruangan.
class DataAdministrasiPage extends StatefulWidget {
  const DataAdministrasiPage({super.key});

  @override
  State<DataAdministrasiPage> createState() => _DataAdministrasiPageState();
}

class _DataAdministrasiPageState extends State<DataAdministrasiPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => context.read<KlinikProvider>().muat());
  }

  @override
  Widget build(BuildContext context) {
    final klinik = context.watch<KlinikProvider>();
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        bottomNavigationBar: const IdentityFooter(),
        appBar: AppBar(
          title: const Text('Data Administrasi'),
          actions: const [TombolListGrid()],
          bottom: const TabBar(tabs: [
            Tab(icon: Icon(Icons.local_hospital), text: 'Poli'),
            Tab(icon: Icon(Icons.schedule), text: 'Jadwal Dokter'),
            Tab(icon: Icon(Icons.meeting_room), text: 'Ruangan'),
          ]),
        ),
        body: klinik.loading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(children: [
                _daftarPoli(context, klinik),
                _daftarJadwal(context, klinik),
                _daftarRuangan(context, klinik),
              ]),
      ),
    );
  }

  Widget _daftarPoli(BuildContext context, KlinikProvider klinik) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final hasil = await dialogFormulir(context,
              judul: 'Tambah Poli', field: ['Nama Poli', 'Keterangan']);
          if (hasil != null && hasil['Nama Poli']!.isNotEmpty) {
            await klinik.simpanPoli(Poli(
                id: KlinikProvider.idBaru(),
                nama: hasil['Nama Poli']!,
                keterangan: hasil['Keterangan']!));
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Poli'),
      ),
      body: DaftarListGrid(
        itemCount: klinik.poli.length,
        itemBuilder: (context, i) {
          final item = klinik.poli[i];
          return KartuInfo(
            icon: Icons.local_hospital,
            judul: item.nama,
            subjudul: [
              '${klinik.jumlahPasienPoli(item.nama)} pasien',
              if (item.keterangan.isNotEmpty) item.keterangan,
            ].join(' • '),
            chip: '${klinik.jumlahPasienPoli(item.nama)} pasien',
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => klinik.hapusPoli(item.id),
            ),
            onTap: () async {
              final hasil = await dialogFormulir(context,
                  judul: 'Ubah Poli',
                  field: [
                    'Nama Poli',
                    'Keterangan'
                  ],
                  awal: {
                    'Nama Poli': item.nama,
                    'Keterangan': item.keterangan
                  });
              if (hasil != null) {
                await klinik.simpanPoli(item.copyWith(
                    nama: hasil['Nama Poli'], keterangan: hasil['Keterangan']));
              }
            },
          );
        },
      ),
    );
  }

  Widget _daftarJadwal(BuildContext context, KlinikProvider klinik) {
    Future<void> buka(JadwalDokter? awal) async {
      final hasil = await showDialog<JadwalDokter>(
        context: context,
        builder: (_) => _DialogJadwal(klinik: klinik, awal: awal),
      );
      if (hasil != null) await klinik.simpanJadwal(hasil);
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => buka(null),
        icon: const Icon(Icons.add),
        label: const Text('Jadwal'),
      ),
      body: klinik.jadwal.isEmpty
          ? const KeadaanKosong(
              icon: Icons.schedule_outlined,
              judul: 'Belum ada jadwal dokter',
              keterangan: 'Tekan Jadwal.',
            )
          : DaftarListGrid(
              itemCount: klinik.jadwal.length,
              itemBuilder: (context, i) {
                final item = klinik.jadwal[i];
                return KartuInfo(
                  icon: Icons.schedule,
                  judul: item.namaDokter,
                  subjudul:
                      '${item.spesialisasi} • ${item.poli} • ${item.ruangan}',
                  chip: '${item.hari} ${item.jam}',
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => klinik.hapusJadwal(item.id),
                  ),
                  onTap: () => buka(item),
                );
              },
            ),
    );
  }

  Widget _daftarRuangan(BuildContext context, KlinikProvider klinik) {
    const field = ['Nama Ruangan', 'Poli', 'Kapasitas'];
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final hasil = await dialogFormulir(context,
              judul: 'Tambah Ruangan', field: field);
          if (hasil != null && hasil['Nama Ruangan']!.isNotEmpty) {
            await klinik.simpanRuangan(Ruangan(
              id: KlinikProvider.idBaru(),
              nama: hasil['Nama Ruangan']!,
              poli: hasil['Poli']!,
              kapasitas: hasil['Kapasitas']!,
            ));
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Ruangan'),
      ),
      body: DaftarListGrid(
        itemCount: klinik.ruangan.length,
        itemBuilder: (context, i) {
          final item = klinik.ruangan[i];
          return KartuInfo(
            icon: Icons.meeting_room,
            judul: item.nama,
            subjudul: [item.poli, item.kapasitas]
                .where((e) => e.isNotEmpty)
                .join(' • '),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => klinik.hapusRuangan(item.id),
            ),
            onTap: () async {
              final hasil = await dialogFormulir(context,
                  judul: 'Ubah Ruangan',
                  field: field,
                  awal: {
                    'Nama Ruangan': item.nama,
                    'Poli': item.poli,
                    'Kapasitas': item.kapasitas,
                  });
              if (hasil != null) {
                await klinik.simpanRuangan(item.copyWith(
                    nama: hasil['Nama Ruangan'],
                    poli: hasil['Poli'],
                    kapasitas: hasil['Kapasitas']));
              }
            },
          );
        },
      ),
    );
  }
}

/// Form jadwal dokter: dokter/poli/ruangan/hari dipilih dari
/// data terdaftar dan jam dipilih, lalu dicek tabrakannya
/// dengan ruangan/dokter lain sebelum disimpan.
class _DialogJadwal extends StatefulWidget {
  const _DialogJadwal({required this.klinik, this.awal});
  final KlinikProvider klinik;
  final JadwalDokter? awal;
  @override
  State<_DialogJadwal> createState() => _DialogJadwalState();
}

class _DialogJadwalState extends State<_DialogJadwal> {
  final _spesialisasi = TextEditingController();
  String? _dokter;
  String? _poli;
  String? _ruangan;
  String _hari = 'Senin';
  TimeOfDay _mulai = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _selesai = const TimeOfDay(hour: 10, minute: 0);
  List<String> _namaDokter = [];
  String? _error;

  static const _hariPilihan = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu'
  ];

  @override
  void initState() {
    super.initState();
    final a = widget.awal;
    if (a != null) {
      _dokter = a.namaDokter.isEmpty ? null : a.namaDokter;
      _poli = a.poli.isEmpty ? null : a.poli;
      _ruangan = a.ruangan.isEmpty ? null : a.ruangan;
      if (_hariPilihan.contains(a.hari)) _hari = a.hari;
      _spesialisasi.text = a.spesialisasi;
      final jam = RegExp(r'(\d{1,2})[.:](\d{2})').allMatches(a.jam).toList();
      if (jam.isNotEmpty) {
        _mulai = TimeOfDay(
            hour: int.parse(jam[0].group(1)!),
            minute: int.parse(jam[0].group(2)!));
      }
      if (jam.length > 1) {
        _selesai = TimeOfDay(
            hour: int.parse(jam[1].group(1)!),
            minute: int.parse(jam[1].group(2)!));
      }
    }
    _muatDokter();
  }

  Future<void> _muatDokter() async {
    final nama = <String>{if (_dokter != null) _dokter!};
    final service = context.read<RemedService>();
    try {
      for (final u in await AkunDatabase().tampilSemua()) {
        if (u.role == 'dokter') nama.add(u.nama);
      }
    } catch (_) {}
    try {
      for (final d in await service.fetchDokter()) {
        nama.add(d.nama);
      }
      for (final u in await service.fetchUsers()) {
        if (u.role == 'dokter') nama.add(u.nama);
      }
    } catch (_) {}
    if (mounted) setState(() => _namaDokter = nama.toList()..sort());
  }

  @override
  void dispose() {
    _spesialisasi.dispose();
    super.dispose();
  }

  String _jam(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';

  void _simpan() {
    if (_dokter == null || _poli == null || _ruangan == null) {
      setState(() => _error = 'Pilih dokter, poli, dan ruangan dulu.');
      return;
    }
    if (_selesai.hour * 60 + _selesai.minute <=
        _mulai.hour * 60 + _mulai.minute) {
      setState(() => _error = 'Jam selesai harus setelah jam mulai.');
      return;
    }
    final jadwal = JadwalDokter(
      id: widget.awal?.id ?? KlinikProvider.idBaru(),
      namaDokter: _dokter!,
      spesialisasi: _spesialisasi.text.trim(),
      poli: _poli!,
      ruangan: _ruangan!,
      hari: _hari,
      jam: '${_jam(_mulai)}-${_jam(_selesai)}',
    );
    final tabrakan = widget.klinik.tabrakanJadwal(jadwal);
    if (tabrakan != null) {
      setState(() => _error = tabrakan);
      return;
    }
    Navigator.pop(context, jadwal);
  }

  Widget _pilih(String label, String? nilai, List<String> pilihan,
      ValueChanged<String?> onChanged) {
    final daftar = {...pilihan, if (nilai != null) nilai}.toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: nilai,
        isExpanded: true,
        decoration: InputDecoration(
            labelText: label, border: const OutlineInputBorder()),
        items: [
          for (final p in daftar) DropdownMenuItem(value: p, child: Text(p))
        ],
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
          widget.awal == null ? 'Tambah Jadwal Dokter' : 'Ubah Jadwal Dokter'),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          _pilih('Nama Dokter', _dokter, _namaDokter,
              (v) => setState(() => _dokter = v)),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              controller: _spesialisasi,
              decoration: const InputDecoration(
                  labelText: 'Spesialisasi', border: OutlineInputBorder()),
            ),
          ),
          _pilih('Poli', _poli, widget.klinik.poli.map((e) => e.nama).toList(),
              (v) => setState(() => _poli = v)),
          _pilih(
              'Ruangan',
              _ruangan,
              widget.klinik.ruangan.map((e) => e.nama).toList(),
              (v) => setState(() => _ruangan = v)),
          _pilih('Hari', _hari, _hariPilihan,
              (v) => setState(() => _hari = v ?? _hari)),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  final t = await showTimePicker(
                      context: context, initialTime: _mulai);
                  if (t != null) setState(() => _mulai = t);
                },
                child: Text('Mulai ${_jam(_mulai)}'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  final t = await showTimePicker(
                      context: context, initialTime: _selesai);
                  if (t != null) setState(() => _selesai = t);
                },
                child: Text('Selesai ${_jam(_selesai)}'),
              ),
            ),
          ]),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
        ]),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal')),
        FilledButton(onPressed: _simpan, child: const Text('Simpan')),
      ],
    );
  }
}
