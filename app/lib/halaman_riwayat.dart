import 'package:material_ui/material_ui.dart';

import 'akademik.dart';
import 'pemuat_data.dart';
import 'umum/komponen.dart';
import 'umum/status.dart';

class HalamanRiwayat extends StatelessWidget {
  const HalamanRiwayat({super.key, required this.repo});
  final AkademikRepository repo;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat IPS dan IPK')),
      body: PemuatData<Khs>(
        ambil: repo.ambilKhs,
        builder: (context, khs) {
          if (khs.daftar.isEmpty) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(
                  height: 360,
                  child: StatusKosong(
                    ikon: Icons.show_chart,
                    judul: 'Belum ada riwayat',
                    saran: 'IPS dan IPK tampil setelah ada nilai semester.',
                  ),
                ),
              ],
            );
          }
          final bernilai = khs.daftar.where((s) => s.ips != null).toList();
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              RingkasanAngka(item: [
                (khs.ipk.toStringAsFixed(2), 'IPK'),
                ('${khs.sksTotal}', 'SKS tempuh'),
              ]),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Perkembangan IPS',
                          style: t.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      if (bernilai.isEmpty)
                        const Text('Belum ada semester bernilai.'),
                      for (final s in bernilai)
                        BatangIp(label: s.judul, nilai: s.ips!),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Rincian per semester', style: t.textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final s in khs.daftar.reversed) ...[
                KartuBaris(
                  judul: s.judul,
                  sub: s.ips == null
                      ? 'Nilai belum keluar'
                      : 'IPS ${s.ips!.toStringAsFixed(2)}'
                          '${s.ipk == null ? '' : ' · IPK ${s.ipk!.toStringAsFixed(2)}'}\n'
                          '${s.sks} SKS semester · ${s.sksKumulatif} SKS kumulatif',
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