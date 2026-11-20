import 'package:material_ui/material_ui.dart';

import 'kelulusan.dart';
import 'pemuat_data.dart';
import 'umum/komponen.dart';

class HalamanKelulusan extends StatelessWidget {
  const HalamanKelulusan({super.key, required this.repo});
  final KelulusanRepository repo;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Pelacak Kelulusan')),
      body: PemuatData<Kelulusan>(
        ambil: repo.ambil,
        builder: (context, k) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            RingkasanAngka(
              item: [
                ('${k.persen.toStringAsFixed(1)}%', 'Progres'),
                ('${k.sksSisa}', 'Sisa SKS'),
                (k.ipk.toStringAsFixed(2), 'IPK'),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Progres kelulusan', style: t.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: k.rasio,
                        minHeight: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('${k.sksLulus} dari ${k.sksTarget} SKS'),
                    const SizedBox(height: 4),
                    Text(
                      'Lulus berarti nilai A, B, atau C (aturan contoh).',
                      style: t.textTheme.bodySmall?.copyWith(
                        color: t.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
              child: Text(
                'Mata kuliah wajib yang belum lulus (${k.wajibBelum.length})',
                style: t.textTheme.titleMedium,
              ),
            ),
            if (k.wajibBelum.isEmpty)
              const Card(
                child: ListTile(
                  leading: Icon(Icons.check_circle_outline),
                  title: Text('Semua mata kuliah wajib sudah lulus.'),
                ),
              ),
            for (final m in k.wajibBelum) ...[
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  title: Text(m.nama),
                  subtitle: Text(
                    '${m.kode} · ${m.sks} SKS · semester ${m.semesterKe}',
                  ),
                  trailing: m.sedangDiambil
                      ? const Chip(label: Text('Sedang diambil'))
                      : null,
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}