import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'notifikasi.dart';
import 'umum/status.dart';

class HalamanPengaturanNotifikasi extends StatefulWidget {
  const HalamanPengaturanNotifikasi({super.key, required this.repo});
  final NotifikasiRepository repo;
  @override
  State<HalamanPengaturanNotifikasi> createState() =>
      _HalamanPengaturanNotifikasiState();
}

class _HalamanPengaturanNotifikasiState
    extends State<HalamanPengaturanNotifikasi> {
  List<PreferensiKelas>? _daftar;
  String? _galat;
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final d = await widget.repo.preferensi();
      if (!mounted) return;
      setState(() {
        _daftar = d;
        _galat = null;
      });
    } on ApiGagal catch (e) {
      if (mounted) setState(() => _galat = e.pesan);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  Future<void> _ubah(PreferensiKelas p, bool nilai) async {
    final lama = _daftar;
    setState(
      () => _daftar = [
        for (final x in lama ?? const <PreferensiKelas>[])
          x.kelasId == p.kelasId ? x.dengan(nilai) : x,
      ],
    );
    try {
      await widget.repo.aturPreferensi(p.kelasId, nilai);
    } on ApiGagal catch (e) {
      if (!mounted) return;
      setState(() => _daftar = lama); // kembalikan bila gagal
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.pesan)));
    }
  }

  Widget _badan() {
    final daftar = _daftar;
    if (daftar == null) {
      if (_memuat) return const StatusMemuat();
      return StatusGalat(
        pesan: _galat ?? 'Data tidak tersedia.',
        onCoba: () {
          setState(() => _memuat = true);
          _muat();
        },
      );
    }
    if (daftar.isEmpty) {
      return const StatusKosong(
        ikon: Icons.groups_outlined,
        judul: 'Belum ada kelas',
        saran: 'Isi KRS lebih dulu agar kelas muncul di sini.',
      );
    }
    final t = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
          child: Text(
            'Matikan kelas yang kabarnya tidak ingin Anda terima.',
            style: t.textTheme.bodyMedium?.copyWith(
              color: t.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < daftar.length; i++) ...[
                if (i > 0)
                  const Divider(height: 1, indent: 16, endIndent: 16),
                SwitchListTile(
                  title: Text(daftar[i].nama),
                  subtitle: Text('Kelas ${daftar[i].kelas}'),
                  value: daftar[i].aktif,
                  onChanged: (v) => _ubah(daftar[i], v),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi per kelas')),
      body: _badan(),
    );
  }
}