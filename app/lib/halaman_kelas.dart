import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'kelas.dart';
import 'pemuat_data.dart';
import 'umum/status.dart';

class HalamanKelas extends StatelessWidget {
  const HalamanKelas({super.key, required this.repo});
  final KelasRepository repo;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Kelas')),
      body: PemuatData<List<KelasSaya>>(
        ambil: repo.daftar,
        builder: (context, daftar) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (daftar.isEmpty)
              const SizedBox(
                height: 360,
                child: StatusKosong(
                  ikon: Icons.groups_outlined,
                  judul: 'Belum ada kelas',
                  saran: 'Isi KRS lebih dulu, kelas akan muncul di sini.',
                ),
              ),
            for (final k in daftar) ...[
              Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push('/kelas/${k.id}'),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: t.colorScheme.primaryContainer,
                          child: Text(
                            k.kelas,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: t.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(k.nama, style: t.textTheme.titleMedium),
                              const SizedBox(height: 4),
                              Text('${k.jadwal} · ${k.ruang}',
                                  style: t.textTheme.bodyMedium),
                              Text(
                                '${k.dosen} · ${k.jumlahAnggota} mahasiswa',
                                style: t.textTheme.bodySmall?.copyWith(
                                    color: t.colorScheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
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