import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import 'akademik.dart';
import 'api_client.dart';
import 'pemuat_data.dart';
import 'surat.dart';
import 'surat_pdf.dart';
import 'umum/komponen.dart';

class HalamanSurat extends StatefulWidget {
  const HalamanSurat({super.key, required this.repo, required this.profilRepo});
  final SuratRepository repo;
  final AkademikRepository profilRepo;
  @override
  State<HalamanSurat> createState() => _HalamanSuratState();
}

class _HalamanSuratState extends State<HalamanSurat> {
  int _versi = 0;
  final _keperluan = TextEditingController();
  bool _sibuk = false;

  @override
  void dispose() {
    _keperluan.dispose();
    super.dispose();
  }

  void _info(String teks) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(teks)));

  Future<(DataSurat, ProfilLengkap)> _ambil() async {
    final h = await Future.wait([widget.repo.ambil(), widget.profilRepo.ambilProfil()]);
    return (h[0] as DataSurat, h[1] as ProfilLengkap);
  }

  Future<void> _ajukan() async {
    final teks = _keperluan.text.trim();
    if (teks.isEmpty) {
      _info('Isi keperluan surat.');
      return;
    }
    setState(() => _sibuk = true);
    try {
      await widget.repo.ajukan(teks);
      if (!mounted) return;
      _keperluan.clear();
      _info('Surat diterbitkan.');
      setState(() => _versi++);
    } on ApiGagal catch (e) {
      if (mounted) _info(e.pesan);
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  Future<void> _cetak(SuratAktif s, ProfilLengkap p) async {
    try {
      await Printing.layoutPdf(
        name: 'Surat_Aktif_${s.nomor}'.replaceAll(RegExp(r'[^\w-]+'), '_'),
        onLayout: (_) => buatSuratAktif(s: s, p: p),
      );
    } on Exception {
      if (mounted) _info('Gagal membuat PDF.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Surat keterangan aktif')),
    body: PemuatData<(DataSurat, ProfilLengkap)>(
      key: ValueKey(_versi),
      ambil: _ambil,
      builder: (context, d) {
        final (data, p) = d;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextField(
              controller: _keperluan,
              maxLength: 150,
              enabled: data.aktif,
              decoration: const InputDecoration(
                labelText: 'Keperluan (contoh: pengajuan beasiswa)',
                border: OutlineInputBorder(),
              ),
            ),
            if (!data.aktif)
              const PitaPeringatan(
                  'Surat hanya dapat dibuat bila Anda memiliki KRS semester aktif.'),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: (_sibuk || !data.aktif) ? null : _ajukan,
              icon: const Icon(Icons.description_outlined),
              label: Text(_sibuk ? 'Memproses...' : 'Terbitkan surat'),
            ),
            const JudulBagian('Riwayat surat'),
            KartuDaftar(
              kosong: 'Belum ada surat.',
              anak: [
                for (final s in data.daftar)
                  ListTile(
                    title: Text(s.nomor),
                    subtitle: Text('${s.keperluan}\n${s.periode}'),
                    isThreeLine: true,
                    trailing: IconButton(
                      tooltip: 'Cetak PDF',
                      icon: const Icon(Icons.print_outlined),
                      onPressed: () => _cetak(s, p),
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