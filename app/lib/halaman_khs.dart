import 'package:material_ui/material_ui.dart';

import 'akademik.dart';
import 'pemuat_data.dart';
import 'umum/komponen.dart';
import 'umum/status.dart';

class HalamanKhs extends StatelessWidget {
  const HalamanKhs({super.key, required this.repo});
  final AkademikRepository repo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kartu Hasil Studi')),
      body: PemuatData<Khs>(
        ambil: repo.ambilKhs,
        builder: (context, khs) {
          if (khs.daftar.isEmpty) {
            return const StatusKosong(
              ikon: Icons.grading,
              judul: 'Belum ada data KHS',
              saran: 'Nilai akan tampil setelah semester berjalan selesai.',
            );
          }
          final urut = khs.daftar.reversed.toList(); // terbaru di atas
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              RingkasanAngka(item: [
                (khs.ipk.toStringAsFixed(2), 'IPK'),
                ('${khs.sksTotal}', 'SKS tempuh'),
              ]),
              const SizedBox(height: 16),
              for (var i = 0; i < urut.length; i++) ...[
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ExpansionTile(
                    initiallyExpanded: i == 0,
                    shape: const Border(),
                    collapsedShape: const Border(),
                    title: Text(urut[i].judul),
                    subtitle: Text(
                      urut[i].ips == null
                          ? 'Nilai belum keluar'
                          : 'IPS ${urut[i].ips!.toStringAsFixed(2)} · ${urut[i].sks} SKS',
                    ),
                    children: [
                      for (final m in urut[i].matakuliah)
                        ListTile(
                          title: Text(m.nama),
                          subtitle: Text('${m.kode} · ${m.sks} SKS'),
                          trailing: m.nilai == null
                              ? Text('Belum ada',
                                  style: Theme.of(context).textTheme.bodySmall)
                              : LencanaNilai(m.nilai!),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          );
        },
      ),
    );
  }
}