import 'package:material_ui/material_ui.dart';

import 'akademik_lanjut.dart';
import 'pemuat_data.dart';
import 'umum/komponen.dart';

class HalamanKurikulum extends StatelessWidget {
  const HalamanKurikulum({super.key, required this.repo});
  final AkademikLanjutRepository repo;

  Widget _status(MkKurikulum m) => switch (m.status) {
    'lulus' || 'mengulang' => LencanaNilai(m.nilai ?? ''),
    'diambil' => const Text('Sedang diambil'),
    _ => const Text('Belum'),
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mata kuliah kurikulum')),
    body: PemuatData<Kurikulum>(
      ambil: repo.ambilKurikulum,
      builder: (context, k) {
        final persen = k.totalSks == 0 ? 0 : k.sksLulus * 100 ~/ k.totalSks;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(k.nama, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            RingkasanAngka(item: [
              ('${k.sksLulus}', 'SKS lulus'),
              ('${k.totalSks}', 'Total SKS'),
              ('$persen%', 'Progres'),
            ]),
            for (final s in k.semester) ...[
              JudulBagian('Semester ${s.ke}'),
              KartuDaftar(anak: [
                for (final m in s.matakuliah)
                  ListTile(
                    title: Text(m.nama),
                    subtitle: Text('${m.kode} · ${m.sks} SKS'),
                    trailing: _status(m),
                  ),
              ]),
            ],
          ],
        );
      },
    ),
  );
}