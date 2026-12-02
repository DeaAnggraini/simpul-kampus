import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'form_kelas.dart';
import 'kelas.dart' show formatWaktu;
import 'pemuat_data.dart';
import 'umum/komponen.dart';

class PengajuanMasuk {
  const PengajuanMasuk(this.id, this.judul, this.status, this.mahasiswa, this.nim);
  final int id;
  final String judul, status, mahasiswa, nim;
}

class CatatanMenunggu {
  const CatatanMenunggu(this.id, this.catatan, this.dibuat, this.mahasiswa);
  final int id;
  final String catatan, dibuat, mahasiswa;
}

class DataDosenSkripsi {
  const DataDosenSkripsi(this.masuk, this.menunggu);
  final List<PengajuanMasuk> masuk;
  final List<CatatanMenunggu> menunggu;
}

class DosenSkripsiRepository {
  DosenSkripsiRepository(this._api);
  final ApiClient _api;

  Future<DataDosenSkripsi> ambil() async {
    final j = await _api.kirim('GET', 'skripsi.php');
    return DataDosenSkripsi(
      [
        for (final m in j['masuk'] as List)
          PengajuanMasuk(
            keInt((m as Map<String, dynamic>)['id']),
            m['judul'] as String,
            m['status'] as String,
            m['mahasiswa'] as String,
            m['nim'].toString(),
          ),
      ],
      [
        for (final m in j['menunggu'] as List)
          CatatanMenunggu(
            keInt((m as Map<String, dynamic>)['id']),
            m['catatan'] as String,
            m['dibuat'] as String,
            m['mahasiswa'] as String,
          ),
      ],
    );
  }

  Future<void> putuskan(int id, String status, {String? alasan}) =>
      _api.kirim('POST', 'skripsi.php', body: {
        'aksi': 'putuskan', 'skripsi_id': id, 'status': status, 'alasan': alasan,
      });

  Future<void> tanggapi(int bimbinganId, String teks) => _api.kirim(
    'POST', 'skripsi.php',
    body: {'aksi': 'tanggapi', 'bimbingan_id': bimbinganId, 'tanggapan': teks},
  );
}

class HalamanBimbinganDosen extends StatefulWidget {
  const HalamanBimbinganDosen({super.key, required this.repo});
  final DosenSkripsiRepository repo;
  @override
  State<HalamanBimbinganDosen> createState() => _HalamanBimbinganDosenState();
}

class _HalamanBimbinganDosenState extends State<HalamanBimbinganDosen> {
  int _versi = 0;

  void _info(String teks) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _jalankan(Future<void> Function() aksi, String sukses) async {
    try {
      await aksi();
      _info(sukses);
      if (mounted) setState(() => _versi++);
    } on ApiGagal catch (e) {
      _info(e.pesan);
    }
  }

  Future<void> _tolak(PengajuanMasuk x) async {
    final alasan = await tampilkanFormTeks(
      context,
      judul: 'Alasan penolakan',
      label: 'Alasan',
      tombol: 'Tolak',
      maksimal: 255,
    );
    if (alasan == null || !mounted) return;
    await _jalankan(() => widget.repo.putuskan(x.id, 'ditolak', alasan: alasan), 'Pengajuan ditolak.');
  }

  Future<void> _tanggapi(CatatanMenunggu c) async {
    final teks = await tampilkanFormTeks(
      context,
      judul: 'Tanggapi ${c.mahasiswa}',
      label: 'Tanggapan',
      tombol: 'Kirim',
      maksimal: 2000,
    );
    if (teks == null || !mounted) return;
    await _jalankan(() => widget.repo.tanggapi(c.id, teks), 'Tanggapan terkirim.');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Bimbingan skripsi')),
    body: PemuatData<DataDosenSkripsi>(
      key: ValueKey(_versi),
      ambil: widget.repo.ambil,
      builder: (context, d) {
        final baru = d.masuk.where((x) => x.status == 'diajukan').toList();
        final aktif = d.masuk.where((x) => x.status == 'disetujui').toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            JudulBagian('Pengajuan baru (${baru.length})'),
            KartuDaftar(
              kosong: 'Tidak ada pengajuan baru.',
              anak: [
                for (final x in baru)
                  ListTile(
                    title: Text('${x.mahasiswa} · ${x.nim}'),
                    subtitle: Text(x.judul),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                        tooltip: 'Setujui',
                        icon: const Icon(Icons.check_circle_outline),
                        onPressed: () => _jalankan(
                            () => widget.repo.putuskan(x.id, 'disetujui'), 'Pengajuan disetujui.'),
                      ),
                      IconButton(
                        tooltip: 'Tolak',
                        icon: const Icon(Icons.cancel_outlined),
                        onPressed: () => _tolak(x),
                      ),
                    ]),
                  ),
              ],
            ),
            JudulBagian('Menunggu tanggapan (${d.menunggu.length})'),
            KartuDaftar(
              kosong: 'Semua catatan sudah ditanggapi.',
              anak: [
                for (final c in d.menunggu)
                  ListTile(
                    title: Text(c.mahasiswa),
                    subtitle: Text('${c.catatan}\n${formatWaktu(c.dibuat)}'),
                    isThreeLine: true,
                    trailing: const Icon(Icons.reply),
                    onTap: () => _tanggapi(c),
                  ),
              ],
            ),
            JudulBagian('Mahasiswa bimbingan (${aktif.length})'),
            KartuDaftar(
              kosong: 'Belum ada mahasiswa bimbingan.',
              anak: [
                for (final x in aktif)
                  ListTile(title: Text('${x.mahasiswa} · ${x.nim}'), subtitle: Text(x.judul)),
              ],
            ),
          ],
        );
      },
    ),
  );
}