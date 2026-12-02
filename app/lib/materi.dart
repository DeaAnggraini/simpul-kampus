import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'unduh_stub.dart' if (dart.library.html) 'unduh_web.dart';

import 'api_client.dart';
import 'dart:typed_data';
import 'form_kelas.dart';
import 'kelas.dart' show formatWaktu;
import 'pemuat_data.dart';
import 'unggah_bytes.dart';

class Materi {
  const Materi(this.id, this.judul, this.namaAsli, this.ukuran, this.dibuat);
  final int id, ukuran;
  final String judul, namaAsli, dibuat;
}

class MateriRepository {
  MateriRepository(this._api);
  final ApiClient _api;

  Future<List<Materi>> daftar(int kelasId) async {
    final j = await _api.kirim('GET', 'materi.php', query: {'kelas_id': '$kelasId'});
    return [
      for (final m in j['data'] as List)
        Materi(
          keInt((m as Map<String, dynamic>)['id']),
          m['judul'] as String,
          m['nama_asli'] as String,
          keInt(m['ukuran']),
          m['dibuat'] as String,
        ),
    ];
  }

  Future<void> unggah(int kelasId, String judul, BerkasPilihan b) =>
      _api.unggahBytes('materi.php', 'berkas', b.bytes, b.name,
          fields: {'kelas_id': '$kelasId', 'judul': judul});


  Future<List<int>> unduh(int id) => _api.unduh('materi_unduh.php', {'id': '$id'});
    Future<void> hapus(int id) => _api.kirim('POST', 'materi_hapus.php', body: {'id': id});

  Future<void> unggahTugas(int tugasId, BerkasPilihan b) =>
      _api.unggahBytes('pengumpulan_berkas.php', 'berkas', b.bytes, b.name,
          fields: {'tugas_id': '$tugasId'});

  Future<List<Pengumpulan>> daftarPengumpulan(int tugasId) async {
    final j = await _api.kirim('GET', 'pengumpulan_daftar.php',
        query: {'tugas_id': '$tugasId'});
    return [
      for (final p in j['data'] as List)
        Pengumpulan(
          keInt((p as Map<String, dynamic>)['mahasiswa_id']),
          p['nama'] as String,
          p['nim'].toString(),
          p['jawaban'] as String?,
          p['berkas_nama'] as String?,
        ),
    ];
  }

  Future<List<int>> unduhPengumpulan(int tugasId, int mahasiswaId) => _api.unduh(
    'pengumpulan_unduh.php',
    {'tugas_id': '$tugasId', 'mahasiswa_id': '$mahasiswaId'},
  );

  Future<void> unggahLampiran(int tugasId, BerkasPilihan b) =>
      _api.unggahBytes('tugas_lampiran.php', 'berkas', b.bytes, b.name,
          fields: {'tugas_id': '$tugasId'});

  Future<List<int>> unduhLampiran(int tugasId) =>
      _api.unduh('tugas_lampiran_unduh.php', {'tugas_id': '$tugasId'});
}

class TabMateri extends StatefulWidget {
  const TabMateri({
    super.key,
    required this.repo,
    required this.kelasId,
    required this.bolehTulis,
  });
  final MateriRepository repo;
  final int kelasId;
  final bool bolehTulis;
  @override
  State<TabMateri> createState() => _TabMateriState();
}

class _TabMateriState extends State<TabMateri> {
  int _versi = 0;
  bool _sibuk = false;

  void _info(String teks) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks)));
  }

  String _ukuran(int b) =>
      b < 1024 * 1024 ? '${(b / 1024).round()} KB' : '${(b / 1048576).toStringAsFixed(1)} MB';

  Future<void> _unggah() async {
    final berkas = await pilihDokumen();
    if (berkas == null || !mounted) return;
    final judul = await tampilkanFormTeks(
      context,
      judul: 'Judul materi',
      label: 'Judul',
      awal: berkas.name.replaceFirst(RegExp(r'\.[^.]+$'), ''),
      tombol: 'Unggah',
      maksimal: 150,
    );
    if (judul == null || !mounted) return;
    setState(() => _sibuk = true);
    try {
      await widget.repo.unggah(widget.kelasId, judul, berkas);
      _info('Materi terunggah.');
      if (mounted) setState(() => _versi++);
    } on ApiGagal catch (e) {
      _info(e.pesan);
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  Future<void> _buka(Materi m) async {
    try {
      final bytes = await widget.repo.unduh(m.id);
      if (kIsWeb) {
        unduhBrowser(m.namaAsli, bytes);
        return;
      }
      final dir = await getTemporaryDirectory();
      // Nama dari server dibersihkan agar tidak bisa menulis ke folder lain
      final aman = m.namaAsli.replaceAll(RegExp(r'[^\w.\- ]'), '_');
      final berkas = await File('${dir.path}/$aman').writeAsBytes(bytes);
      final hasil = await OpenFilex.open(berkas.path);
      if (hasil.type != ResultType.done) {
        _info('Tidak ada aplikasi untuk membuka berkas ini.');
      }
    } on ApiGagal catch (e) {
      _info(e.pesan);
    } on Exception {
      _info('Berkas tidak dapat dibuka.');
    }
  }

    Future<void> _hapus(Materi m) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus materi?'),
        content: Text(m.judul),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (yakin != true || !mounted) return;
    try {
      await widget.repo.hapus(m.id);
      _info('Materi dihapus.');
      if (mounted) setState(() => _versi++);
    } on ApiGagal catch (e) {
      _info(e.pesan);
    }
  }

  @override
  Widget build(BuildContext context) => PemuatData<List<Materi>>(
    key: ValueKey(_versi),
    ambil: () => widget.repo.daftar(widget.kelasId),
    builder: (context, daftar) => ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        if (widget.bolehTulis)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FilledButton.icon(
              onPressed: _sibuk ? null : _unggah,
              icon: const Icon(Icons.upload_file),
              label: Text(_sibuk ? 'Mengunggah...' : 'Unggah materi (PDF/Word)'),
            ),
          ),
        if (daftar.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 48),
            child: Center(child: Text('Belum ada materi.')),
          ),
        for (final m in daftar)
          Card(
            child: ListTile(
              leading: Icon(m.namaAsli.toLowerCase().endsWith('.pdf')
                  ? Icons.picture_as_pdf_outlined
                  : Icons.description_outlined),
              title: Text(m.judul),
              subtitle: Text('${m.namaAsli} · ${_ukuran(m.ukuran)}\n${formatWaktu(m.dibuat)}'),
              isThreeLine: true,
              trailing: widget.bolehTulis
                  ? IconButton(
                      tooltip: 'Hapus',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _hapus(m),
                    )
                  : const Icon(Icons.download_outlined),
              onTap: () => _buka(m),
            ),
          ),
      ],
    ),
  );
}
class Pengumpulan {
  const Pengumpulan(this.mahasiswaId, this.nama, this.nim, this.jawaban, this.berkasNama);
  final int mahasiswaId;
  final String nama, nim;
  final String? jawaban, berkasNama;
}

/// Simpan ke folder sementara lalu buka dengan aplikasi lain. false = tidak ada aplikasi pembuka.
Future<bool> bukaBerkas(String nama, List<int> bytes) async {
  if (kIsWeb) {
    unduhBrowser(nama, bytes);
    return true;
  }
  final dir = await getTemporaryDirectory();
  final aman = nama.replaceAll(RegExp(r'[^\w.\- ]'), '_');
  final berkas = await File('${dir.path}/$aman').writeAsBytes(bytes);
  return (await OpenFilex.open(berkas.path)).type == ResultType.done;
}

class BerkasPilihan {
  const BerkasPilihan(this.name, this.bytes);
  final String name;
  final Uint8List bytes;
}

/// Satu tempat untuk memilih dokumen. Dibaca sebagai byte agar jalan di web juga.
Future<BerkasPilihan?> pilihDokumen() async {
  final f = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: ['pdf', 'doc', 'docx'],
  );
  if (f == null) return null;
  return BerkasPilihan(f.name, await f.readAsBytes());
}