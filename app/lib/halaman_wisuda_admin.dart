import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'form_kelas.dart';
import 'pemuat_data.dart';
import 'umum/komponen.dart';

class PendaftarWisuda {
  const PendaftarWisuda(this.mahasiswaId, this.nama, this.nim, this.status, this.catatan);
  final int mahasiswaId;
  final String nama, nim, status;
  final String? catatan;
}

class WisudaAdminRepository {
  WisudaAdminRepository(this._api);
  final ApiClient _api;

  Future<List<PendaftarWisuda>> ambil() async {
    final j = await _api.kirim('GET', 'wisuda.php');
    return [
      for (final p in j['data'] as List)
        PendaftarWisuda(
          keInt((p as Map<String, dynamic>)['mahasiswa_id']),
          p['nama'] as String,
          p['nim'].toString(),
          p['status'] as String,
          p['catatan'] as String?,
        ),
    ];
  }

  Future<void> validasi(int mahasiswaId, String status, {String? catatan}) =>
      _api.kirim('POST', 'wisuda.php',
          body: {'mahasiswa_id': mahasiswaId, 'status': status, 'catatan': catatan});
}

class HalamanWisudaAdmin extends StatefulWidget {
  const HalamanWisudaAdmin({super.key, required this.repo});
  final WisudaAdminRepository repo;
  @override
  State<HalamanWisudaAdmin> createState() => _HalamanWisudaAdminState();
}

class _HalamanWisudaAdminState extends State<HalamanWisudaAdmin> {
  int _versi = 0;

  void _info(String teks) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _putuskan(PendaftarWisuda p, String status) async {
    String? catatan;
    if (status == 'ditolak') {
      catatan = await tampilkanFormTeks(
        context,
        judul: 'Alasan penolakan',
        label: 'Alasan',
        tombol: 'Tolak',
        maksimal: 255,
      );
      if (catatan == null || !mounted) return;
    }
    try {
      await widget.repo.validasi(p.mahasiswaId, status, catatan: catatan);
      _info(status == 'valid' ? 'Pendaftaran divalidasi.' : 'Pendaftaran ditolak.');
      if (mounted) setState(() => _versi++);
    } on ApiGagal catch (e) {
      _info(e.pesan);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Validasi wisuda')),
    body: PemuatData<List<PendaftarWisuda>>(
      key: ValueKey(_versi),
      ambil: widget.repo.ambil,
      builder: (context, daftar) {
        final menunggu = daftar.where((p) => p.status == 'diajukan').toList();
        final selesai = daftar.where((p) => p.status != 'diajukan').toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            JudulBagian('Menunggu validasi (${menunggu.length})'),
            KartuDaftar(
              kosong: 'Tidak ada pendaftaran baru.',
              anak: [
                for (final p in menunggu)
                  ListTile(
                    title: Text(p.nama),
                    subtitle: Text(p.nim),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                        tooltip: 'Validasi',
                        icon: const Icon(Icons.check_circle_outline),
                        onPressed: () => _putuskan(p, 'valid'),
                      ),
                      IconButton(
                        tooltip: 'Tolak',
                        icon: const Icon(Icons.cancel_outlined),
                        onPressed: () => _putuskan(p, 'ditolak'),
                      ),
                    ]),
                  ),
              ],
            ),
            JudulBagian('Sudah diproses (${selesai.length})'),
            KartuDaftar(
              kosong: 'Belum ada.',
              anak: [
                for (final p in selesai)
                  ListTile(
                    title: Text('${p.nama} · ${p.nim}'),
                    subtitle: Text(
                      p.status == 'valid' ? 'Valid' : 'Ditolak${p.catatan == null ? '' : ': ${p.catatan}'}',
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    ),
  );
}