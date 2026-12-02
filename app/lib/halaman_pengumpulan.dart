import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'materi.dart';
import 'pemuat_data.dart';
import 'umum/komponen.dart';

class HalamanPengumpulan extends StatelessWidget {
  const HalamanPengumpulan({
    super.key,
    required this.repo,
    required this.tugasId,
    required this.judul,
  });
  final MateriRepository repo;
  final int tugasId;
  final String judul;

  Future<void> _buka(BuildContext context, Pengumpulan p) async {
    void info(String t) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));
      }
    }

    try {
      final bytes = await repo.unduhPengumpulan(tugasId, p.mahasiswaId);
      if (!await bukaBerkas(p.berkasNama ?? 'berkas', bytes)) {
        info('Tidak ada aplikasi untuk membuka berkas ini.');
      }
    } on ApiGagal catch (e) {
      info(e.pesan);
    } on Exception {
      info('Berkas tidak dapat dibuka.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(judul)),
    body: PemuatData<List<Pengumpulan>>(
      ambil: () => repo.daftarPengumpulan(tugasId),
      builder: (context, daftar) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          JudulBagian('Pengumpul (${daftar.length})'),
          KartuDaftar(
            kosong: 'Belum ada yang mengumpulkan.',
            anak: [
              for (final p in daftar)
                ListTile(
                  title: Text('${p.nama} · ${p.nim}'),
                  subtitle: Text(p.jawaban ?? 'Hanya melampirkan berkas'),
                  trailing: p.berkasNama == null
                      ? null
                      : IconButton(
                          tooltip: 'Buka ${p.berkasNama}',
                          icon: const Icon(Icons.download_outlined),
                          onPressed: () => _buka(context, p),
                        ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}