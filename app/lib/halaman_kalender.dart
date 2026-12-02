import 'package:material_ui/material_ui.dart';

import 'akademik_lanjut.dart';
import 'pemuat_data.dart';
import 'umum/komponen.dart';

const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String _rentang(Kegiatan k) {
  final a = k.mulai, b = k.selesai;
  final m = _bulan[a.month - 1].substring(0, 3);
  if (b == null || b == a) return '${a.day} $m ${a.year}';
  final n = _bulan[b.month - 1].substring(0, 3);
  if (a.month == b.month && a.year == b.year) return '${a.day}–${b.day} $m ${a.year}';
  return '${a.day} $m – ${b.day} $n ${b.year}';
}

IconData _ikon(String jenis) => switch (jenis) {
  'kuliah' => Icons.school_outlined,
  'ujian' => Icons.quiz_outlined,
  'krs' => Icons.edit_note,
  'libur' => Icons.beach_access_outlined,
  _ => Icons.event_outlined,
};

class HalamanKalender extends StatelessWidget {
  const HalamanKalender({super.key, required this.repo});
  final AkademikLanjutRepository repo;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Kalender akademik')),
    body: PemuatData<List<Kegiatan>>(
      ambil: repo.ambilKalender,
      builder: (context, daftar) {
        final h = DateTime.now();
        final hari = DateTime(h.year, h.month, h.day);
        bool lewat(Kegiatan k) => hari.isAfter(k.selesai ?? k.mulai);
        bool jalan(Kegiatan k) => !hari.isBefore(k.mulai) && !lewat(k);

        Widget baris(Kegiatan k) => ListTile(
          leading: Icon(_ikon(k.jenis)),
          title: Text(k.judul),
          subtitle: Text(_rentang(k)),
          trailing: jalan(k) ? const Chip(label: Text('Berlangsung')) : null,
        );

        final akan = daftar.where((k) => !lewat(k)).toList();
        final lalu = daftar.where(lewat).toList().reversed.toList();
        final perBulan = <String, List<Kegiatan>>{};
        for (final k in akan) {
          (perBulan['${_bulan[k.mulai.month - 1]} ${k.mulai.year}'] ??= []).add(k);
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            if (daftar.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 24),
                child: Center(child: Text('Belum ada kegiatan.')),
              ),
            for (final e in perBulan.entries) ...[
              JudulBagian(e.key),
              KartuDaftar(anak: [for (final k in e.value) baris(k)]),
            ],
            if (lalu.isNotEmpty) ...[
              const JudulBagian('Sudah lewat'),
              Opacity(
                opacity: 0.6,
                child: KartuDaftar(anak: [for (final k in lalu) baris(k)]),
              ),
            ],
          ],
        );
      },
    ),
  );
}