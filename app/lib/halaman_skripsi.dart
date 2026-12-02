import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'form_kelas.dart';
import 'kelas.dart' show formatWaktu;
import 'pemuat_data.dart';
import 'umum/komponen.dart';

class Bimbingan {
  const Bimbingan(this.catatan, this.tanggapan, this.dibuat);
  final String catatan, dibuat;
  final String? tanggapan;
}

class Skripsi {
  const Skripsi({
    required this.judul,
    required this.status,
    required this.dosen,
    required this.bimbingan,
    this.alasan,
  });
  final String judul, status, dosen; // status: diajukan | disetujui | ditolak
  final String? alasan;
  final List<Bimbingan> bimbingan;
}

class DataSkripsi {
  const DataSkripsi(this.skripsi, this.dosen);
  final Skripsi? skripsi;
  final List<({int id, String nama})> dosen;
}

class SkripsiRepository {
  SkripsiRepository(this._api);
  final ApiClient _api;

  Future<DataSkripsi> ambil() async {
    final j = await _api.kirim('GET', 'skripsi.php');
    final s = j['skripsi'] as Map<String, dynamic>?;
    return DataSkripsi(
      s == null
          ? null
          : Skripsi(
              judul: s['judul'] as String,
              status: s['status'] as String,
              dosen: s['dosen'] as String,
              alasan: s['alasan'] as String?,
              bimbingan: [
                for (final b in s['bimbingan'] as List)
                  Bimbingan(
                    (b as Map<String, dynamic>)['catatan'] as String,
                    b['tanggapan'] as String?,
                    b['dibuat'] as String,
                  ),
              ],
            ),
      [
        for (final d in j['dosen'] as List)
          (id: keInt((d as Map<String, dynamic>)['id']), nama: d['nama'] as String),
      ],
    );
  }

  Future<void> ajukan(int dosenId, String judul) => _api.kirim('POST', 'skripsi.php',
      body: {'aksi': 'ajukan', 'dosen_id': dosenId, 'judul': judul});

  Future<void> catat(String catatan) =>
      _api.kirim('POST', 'skripsi.php', body: {'aksi': 'catat', 'catatan': catatan});
}

class HalamanSkripsi extends StatefulWidget {
  const HalamanSkripsi({super.key, required this.repo});
  final SkripsiRepository repo;
  @override
  State<HalamanSkripsi> createState() => _HalamanSkripsiState();
}

class _HalamanSkripsiState extends State<HalamanSkripsi> {
  int _versi = 0;
  final _judul = TextEditingController();
  int? _dosen;
  bool _sibuk = false;

  @override
  void dispose() {
    _judul.dispose();
    super.dispose();
  }

  void _info(String teks) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(teks)));

  Future<void> _jalankan(Future<void> Function() aksi, String sukses) async {
    setState(() => _sibuk = true);
    try {
      await aksi();
      if (!mounted) return;
      _info(sukses);
      setState(() => _versi++);
    } on ApiGagal catch (e) {
      if (mounted) _info(e.pesan);
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  Future<void> _catat() async {
    final teks = await tampilkanFormTeks(
      context,
      judul: 'Catatan bimbingan',
      label: 'Apa yang dibahas?',
      tombol: 'Kirim',
      maksimal: 2000,
    );
    if (teks == null || !mounted) return;
    await _jalankan(() => widget.repo.catat(teks), 'Catatan terkirim.');
  }

  Widget _formAjukan(DataSkripsi d) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TextField(
        controller: _judul,
        maxLength: 200,
        maxLines: 2,
        decoration: const InputDecoration(
            labelText: 'Judul skripsi', border: OutlineInputBorder()),
      ),
      const SizedBox(height: 12),
      DropdownMenu<int>(
        expandedInsets: EdgeInsets.zero,
        label: const Text('Dosen pembimbing'),
        dropdownMenuEntries: [
          for (final x in d.dosen) DropdownMenuEntry(value: x.id, label: x.nama),
        ],
        onSelected: (v) => setState(() => _dosen = v),
      ),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: _sibuk
            ? null
            : () {
                final j = _judul.text.trim();
                if (j.isEmpty || _dosen == null) {
                  _info('Isi judul dan pilih dosen pembimbing.');
                  return;
                }
                _jalankan(() => widget.repo.ajukan(_dosen!, j), 'Pengajuan terkirim.');
              },
        child: Text(_sibuk ? 'Mengirim...' : 'Ajukan pembimbing'),
      ),
    ],
  );

  Widget _isi(DataSkripsi d) {
    final w = Theme.of(context).colorScheme;
    final s = d.skripsi;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (s != null)
          Card(
            margin: EdgeInsets.zero,
            color: switch (s.status) {
              'disetujui' => w.primaryContainer,
              'ditolak' => w.errorContainer,
              _ => w.secondaryContainer,
            },
            child: ListTile(
              title: Text(s.judul),
              subtitle: Text(switch (s.status) {
                'disetujui' => 'Disetujui · Pembimbing ${s.dosen}',
                'ditolak' =>
                  'Ditolak oleh ${s.dosen}${s.alasan == null ? '' : '\nAlasan: ${s.alasan}'}',
                _ => 'Menunggu persetujuan ${s.dosen}',
              }),
              isThreeLine: s.status == 'ditolak',
            ),
          ),
        if (s == null || s.status == 'ditolak') ...[
          JudulBagian(s == null ? 'Ajukan pembimbing' : 'Ajukan ulang'),
          _formAjukan(d),
        ],
        if (s != null && s.status == 'disetujui') ...[
          JudulBagian('Catatan bimbingan',
              aksi: 'Tambah', onAksi: _sibuk ? null : _catat),
          KartuDaftar(
            kosong: 'Belum ada catatan bimbingan.',
            anak: [
              for (final b in s.bimbingan)
                ListTile(
                  title: Text(b.catatan),
                  subtitle: Text(
                    '${formatWaktu(b.dibuat)}\n'
                    '${b.tanggapan == null ? 'Menunggu tanggapan dosen' : 'Tanggapan: ${b.tanggapan}'}',
                  ),
                  isThreeLine: true,
                ),
            ],
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Skripsi')),
    body: PemuatData<DataSkripsi>(
      key: ValueKey(_versi),
      ambil: widget.repo.ambil,
      builder: (context, d) => _isi(d),
    ),
  );
}