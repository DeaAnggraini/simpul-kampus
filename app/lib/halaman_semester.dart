import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import 'akademik.dart';
import 'cetak_pdf.dart';
import 'pemuat_data.dart';
import 'umum/komponen.dart';

class HalamanSemester extends StatelessWidget {
  const HalamanSemester({super.key, required this.repo});
  final AkademikRepository repo;

  Future<(Khs, ProfilLengkap)> _ambil() async {
    final h = await Future.wait([repo.ambilKhs(), repo.ambilProfil()]);
    return (h[0] as Khs, h[1] as ProfilLengkap);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('KRS & KHS per semester')),
    body: PemuatData<(Khs, ProfilLengkap)>(
      ambil: _ambil,
      builder: (context, d) => _Isi(khs: d.$1, p: d.$2),
    ),
  );
}

class _Isi extends StatefulWidget {
  const _Isi({required this.khs, required this.p});
  final Khs khs;
  final ProfilLengkap p;
  @override
  State<_Isi> createState() => _IsiState();
}

class _IsiState extends State<_Isi> {
  late int _i = widget.khs.daftar.length - 1; // mulai dari semester terbaru
  bool _tampilKhs = false;
  bool _cetak = false;

  Future<void> _cetakPdf(Semester s) async {
    setState(() => _cetak = true);
    try {
      await Printing.layoutPdf(
        name: '${_tampilKhs ? 'KHS' : 'KRS'}_${widget.p.nim}_${s.judul}'
            .replaceAll(RegExp(r'[^\w-]+'), '_'),
        onLayout: (_) => buatPdf(khs: _tampilKhs, p: widget.p, s: s),
      );
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membuat PDF. Coba lagi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _cetak = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final daftar = widget.khs.daftar;
    if (daftar.isEmpty) {
      return const Center(child: Text('Belum ada data semester.'));
    }
    final s = daftar[_i];
    final sks = s.matakuliah.fold<int>(0, (a, m) => a + m.sks);
    final adaNilai = s.matakuliah.any((m) => m.nilai != null);
    final jenis = _tampilKhs ? 'KHS' : 'KRS';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        DropdownMenu<int>(
          expandedInsets: EdgeInsets.zero,
          initialSelection: _i,
          label: const Text('Semester'),
          dropdownMenuEntries: [
            for (var i = 0; i < daftar.length; i++)
              DropdownMenuEntry(value: i, label: daftar[i].judul),
          ],
          onSelected: (v) => setState(() => _i = v ?? _i),
        ),
        const SizedBox(height: 12),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('KRS'), icon: Icon(Icons.edit_note)),
            ButtonSegment(value: true, label: Text('KHS'), icon: Icon(Icons.grading)),
          ],
          selected: {_tampilKhs},
          onSelectionChanged: (v) => setState(() => _tampilKhs = v.first),
        ),
        if (_tampilKhs) ...[
          const SizedBox(height: 12),
          RingkasanAngka(item: [
            (s.ips?.toStringAsFixed(2) ?? '-', 'IPS'),
            (s.ipk?.toStringAsFixed(2) ?? '-', 'IPK'),
            ('${s.sks}', 'SKS bernilai'),
          ]),
        ],
        JudulBagian('Mata kuliah · $sks SKS'),
        KartuDaftar(
          kosong: 'Belum ada mata kuliah.',
          anak: [
            for (final m in s.matakuliah)
              ListTile(
                title: Text(m.nama),
                subtitle: Text('${m.kode} · ${m.sks} SKS'),
                trailing: _tampilKhs ? LencanaNilai(m.nilai ?? '') : null,
              ),
          ],
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: (_cetak || (_tampilKhs && !adaNilai)) ? null : () => _cetakPdf(s),
          icon: const Icon(Icons.print_outlined),
          label: Text(_cetak ? 'Menyiapkan...' : 'Cetak $jenis (PDF)'),
        ),
        if (_tampilKhs && !adaNilai)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Nilai semester ini belum keluar.', textAlign: TextAlign.center),
          ),
      ],
    );
  }
}