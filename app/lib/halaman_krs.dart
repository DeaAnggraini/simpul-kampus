import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'krs.dart';
import 'umum/status.dart';

class HalamanKrs extends StatefulWidget {
  const HalamanKrs({super.key, required this.repo});
  final KrsRepository repo;
  @override
  State<HalamanKrs> createState() => _HalamanKrsState();
}

class _HalamanKrsState extends State<HalamanKrs> {
  DataKrs? _data;
  final Set<int> _dipilih = {};
  bool _memuat = true;
  bool _menyimpan = false;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final data = await widget.repo.ambil();
      if (!mounted) return;
      setState(() {
        _data = data;
        _galat = null;
        _dipilih
          ..clear()
          ..addAll([
            for (final k in data.kelas)
              if (k.diambil) k.kelasId,
          ]);
      });
    } on ApiGagal catch (e) {
      if (mounted) setState(() => _galat = e.pesan);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  List<KelasTawaran> get _terpilih => [
    for (final k in _data?.kelas ?? const <KelasTawaran>[])
      if (_dipilih.contains(k.kelasId)) k,
  ];

  int _total(Iterable<KelasTawaran> daftar) =>
      daftar.fold(0, (s, k) => s + k.sks);

  /// Alasan sebuah kelas tidak bisa dipilih, atau null bila boleh.
  String? _alasan(KelasTawaran k) {
    if (_dipilih.contains(k.kelasId)) return null;
    if (k.sudahLulus) return 'Sudah lulus';
    if (k.penuh) return 'Kelas penuh';
    final lain = [
      for (final x in _terpilih)
        if (x.mkId != k.mkId) x,
    ];
    for (final x in lain) {
      if (k.bentrok(x)) return 'Bentrok dengan ${x.nama}';
    }
    if (_total(lain) + k.sks > (_data?.batasSks ?? 0)) {
      return 'Melebihi batas SKS';
    }
    return null;
  }

  void _ubah(KelasTawaran k, bool? pilih) {
    setState(() {
      if (pilih == true) {
        _dipilih.removeWhere(
          (id) => (_data?.kelas ?? const <KelasTawaran>[]).any(
            (x) => x.kelasId == id && x.mkId == k.mkId,
          ),
        );
        _dipilih.add(k.kelasId);
      } else {
        _dipilih.remove(k.kelasId);
      }
    });
  }

  Future<void> _simpan() async {
    setState(() => _menyimpan = true);
    try {
      final total = await widget.repo.simpan(_dipilih.toList());
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('KRS tersimpan ($total SKS).')));
      await _muat();
    } on ApiGagal catch (e) {
      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('KRS belum tersimpan',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                Flexible(child: SingleChildScrollView(child: Text(e.pesan))),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Tutup'),
                ),
              ],
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  Widget _baris(KelasTawaran k) {
    final alasan = _alasan(k);
    final w = Theme.of(context).colorScheme;
    final dipilih = _dipilih.contains(k.kelasId);
    return Card(
      clipBehavior: Clip.antiAlias,
      color: dipilih ? w.primaryContainer : null,
      child: CheckboxListTile(
        value: dipilih,
        onChanged: alasan == null ? (v) => _ubah(k, v) : null,
        controlAffinity: ListTileControlAffinity.leading,
        isThreeLine: true,
        title: Text('${k.nama} · Kelas ${k.kelas}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${k.kode} · ${k.sks} SKS · ${k.jadwal} · ${k.ruang}'),
            Text('${k.dosen} · Terisi ${k.terisi}/${k.kuota}'),
            if (alasan != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(alasan,
                    style: TextStyle(
                        color: w.error, fontWeight: FontWeight.w600)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _isi() {
    final data = _data;
    if (data == null) {
      if (_memuat) return const StatusMemuat();
      return StatusGalat(
        pesan: _galat ?? 'Data tidak tersedia.',
        onCoba: () {
          setState(() => _memuat = true);
          _muat();
        },
      );
    }
    final total = _total(_terpilih);
    final rasio = data.batasSks == 0
        ? 0.0
        : (total / data.batasSks).clamp(0, 1).toDouble();
    final t = Theme.of(context);
    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('KRS ${data.tahun}', style: t.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                        value: rasio, minHeight: 10),
                  ),
                  const SizedBox(height: 8),
                  Text('$total dari ${data.batasSks} SKS',
                      style: t.textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Kelas yang tidak bisa dipilih ditandai alasannya dengan warna merah.',
                    style: t.textTheme.bodySmall
                        ?.copyWith(color: t.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (data.kelas.isEmpty)
            const SizedBox(
              height: 240,
              child: StatusKosong(
                ikon: Icons.event_busy,
                judul: 'Belum ada kelas ditawarkan',
                saran: 'Belum ada kelas untuk kurikulum Anda.',
              ),
            ),
          for (final k in data.kelas) ...[
            _baris(k),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengisian KRS')),
      body: _isi(),
      bottomNavigationBar: _data == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: (_menyimpan || _dipilih.isEmpty) ? null : _simpan,
                  icon: const Icon(Icons.save),
                  label: Text(_menyimpan ? 'Menyimpan…' : 'Simpan KRS'),
                ),
              ),
            ),
    );
  }
}