import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'api_client.dart';
import 'form_kelas.dart';
import 'kelas.dart';
import 'materi.dart';
import 'halaman_pengumpulan.dart';
import 'umum/status.dart';

class HalamanDetailKelas extends StatefulWidget {
  const HalamanDetailKelas({
    super.key,
    required this.repo,
    required this.kelasId,
    this.materiRepo,
  });
  final KelasRepository repo;
  final int kelasId;
  final MateriRepository? materiRepo;
  @override
  State<HalamanDetailKelas> createState() => _HalamanDetailKelasState();
}

class _HalamanDetailKelasState extends State<HalamanDetailKelas>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  DetailKelas? _data;
  String? _galat;
  bool _memuat = true;
  int? _sedangUnggah;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
    _tab.addListener(() {
      if (!_tab.indexIsChanging) {
        setState(() {}); // ganti tombol tambah sesuai tab
      }
    });
    _muat();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    try {
      final d = await widget.repo.detail(widget.kelasId);
      if (!mounted) return;
      setState(() {
        _data = d;
        _galat = null;
      });
    } on ApiGagal catch (e) {
      if (mounted) setState(() => _galat = e.pesan);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  void _info(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _jalankan(Future<void> Function() aksi, String sukses) async {
    try {
      await aksi();
      _info(sukses);
      await _muat();
    } on ApiGagal catch (e) {
      _info(e.pesan);
    }
  }

  Future<void> _tambahPengumuman() async {
    final isi = await tampilkanFormTeks(
      context,
      judul: 'Pengumuman baru',
      label: 'Isi pengumuman',
    );
    if (isi == null || !mounted) return;
    await _jalankan(
      () => widget.repo.buatPengumuman(widget.kelasId, isi),
      'Pengumuman terkirim.',
    );
  }

  Future<void> _tambahTugas() async {
    final data = await tampilkanFormTugas(context);
    if (data == null || !mounted) return;
    try {
      await widget.repo.buatTugas(
        widget.kelasId,
        judul: data.judul,
        deskripsi: data.deskripsi,
        tenggat: data.tenggat,
      );
      await _muat();
      final repo = widget.materiRepo;
      if (data.lampiran != null && repo != null) {
        // Server tidak mengirim id tugas baru, jadi ambil id terbesar dengan judul yang sama
        final cocok = (_data?.tugas ?? []).where((x) => x.judul == data.judul);
        if (cocok.isNotEmpty) {
          final id = cocok.map((x) => x.id).reduce((a, b) => a > b ? a : b);
          await repo.unggahLampiran(id, data.lampiran!);
          await _muat();
        }
      }
      _info(data.lampiran == null ? 'Tugas dibuat.' : 'Tugas dan lampiran terkirim.');
    } on ApiGagal catch (e) {
      _info(e.pesan);
    } catch (_) {
      _info('Lampiran gagal diunggah. Anda bisa melampirkannya lagi dari kartu tugas.');
    }
  }

  Future<void> _kumpul(Tugas t) async {
    if (t.lewat) {
      _info('Tenggat sudah lewat.');
      return;
    }
    final jawaban = await tampilkanFormTeks(
      context,
      judul: t.judul,
      label: 'Jawaban atau tautan',
      awal: t.jawaban ?? '',
      tombol: t.terkirim ? 'Perbarui' : 'Kumpulkan',
      maksimal: 2000,
    );
    if (jawaban == null || !mounted) return;
    await _jalankan(
      () => widget.repo.kumpul(t.id, jawaban),
      'Tugas terkumpul.',
    );
  }

  Future<void> _lampirkan(Tugas t) async {
    final repo = widget.materiRepo;
    if (repo == null) {
      _info('Fitur berkas tidak tersedia.');
      return;
    }
    final f = await pilihDokumen();
    if (f == null || !mounted) return;
    setState(() => _sedangUnggah = t.id);
    try {
      await repo.unggahTugas(t.id, f);
      _info('Berkas "${f.name}" berhasil diunggah.');
      await _muat();
    } on ApiGagal catch (e) {
      _info(e.pesan);
    } catch (_) {
      _info('Berkas tidak dapat dibaca atau diunggah.');
    } finally {
      if (mounted) setState(() => _sedangUnggah = null);
    }
  }
  
  Future<void> _lampirkanSoal(Tugas t) async {
    final repo = widget.materiRepo;
    if (repo == null) return;
    final f = await pilihDokumen();
    if (f == null || !mounted) return;
    try {
      await repo.unggahLampiran(t.id, f);
      _info('Lampiran terkirim.');
      await _muat();
    } on ApiGagal catch (e) {
      _info(e.pesan);
    } catch (_) {
      _info('Berkas tidak dapat dibaca atau diunggah.');
    }
  }

  Future<void> _bukaLampiran(Tugas t) async {
    final repo = widget.materiRepo;
    if (repo == null) return;
    try {
      final bytes = await repo.unduhLampiran(t.id);
      final ok = await bukaBerkas(t.lampiranNama ?? 'lampiran', bytes);
      if (!ok) _info('Tidak ada aplikasi untuk membuka berkas ini.');
    } on ApiGagal catch (e) {
      _info(e.pesan);
    } catch (_) {
      _info('Berkas tidak dapat dibuka.');
    }
  }  

  void _lihatPengumpulan(Tugas t) {
    final repo = widget.materiRepo;
    if (repo == null) return;
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => HalamanPengumpulan(repo: repo, tugasId: t.id, judul: t.judul),
    ));
  }

  Future<void> _gabung(String url) async {
    try {
      final berhasil = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!berhasil) _info('Tautan rapat tidak dapat dibuka.');
    } on Exception {
      _info('Tautan rapat tidak dapat dibuka.');
    }
  }

  Widget _header(DetailKelas d) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Card(
        color: t.colorScheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${d.kode} · Kelas ${d.kelas}',
                      style: t.textTheme.titleSmall?.copyWith(
                          color: t.colorScheme.onPrimaryContainer),
                    ),
                    const SizedBox(height: 4),
                    Text('${d.jadwal} · ${d.ruang}',
                        style: TextStyle(
                            color: t.colorScheme.onPrimaryContainer)),
                    Text(d.dosen,
                        style: TextStyle(
                            color: t.colorScheme.onPrimaryContainer)),
                  ],
                ),
              ),
              if (d.tautanRapat != null) ...[
                const SizedBox(width: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48)),
                  onPressed: () => _gabung(d.tautanRapat!),
                  icon: const Icon(Icons.videocam),
                  label: const Text('Rapat'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _kosong(IconData ikon, String judul) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 320, child: StatusKosong(ikon: ikon, judul: judul)),
        ],
      );

  // Ruang bawah agar tombol tambah tidak menutup item terakhir
  EdgeInsets _pad(bool bolehTulis) =>
      EdgeInsets.fromLTRB(16, 8, 16, bolehTulis ? 88 : 16);

  Widget _tabPengumuman(DetailKelas d) => RefreshIndicator(
        onRefresh: _muat,
        child: d.pengumuman.isEmpty
            ? _kosong(Icons.campaign_outlined, 'Belum ada pengumuman')
            : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: _pad(d.bolehTulis),
                children: [
                  for (final p in d.pengumuman) ...[
                    Card(
                      child: ListTile(
                        title: Text(p.isi),
                        subtitle:
                            Text('${p.penulis} · ${formatWaktu(p.dibuat)}'),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
      );

  Widget _lencana(Tugas t, bool dosen) {
    final w = Theme.of(context).colorScheme;
    if (dosen) return Text('${t.jumlahTerkirim} terkumpul');
    if (t.terkirim || t.berkasNama != null) {
      return const Chip(
        avatar: Icon(Icons.check, size: 16),
        label: Text('Terkumpul'),
      );
    }
    if (t.lewat) {
      return Chip(
        backgroundColor: w.errorContainer,
        label: Text('Terlambat', style: TextStyle(color: w.onErrorContainer)),
      );
    }
    return const Chip(label: Text('Belum'));
  }

  Widget _tabTugas(DetailKelas d) => RefreshIndicator(
        onRefresh: _muat,
        child: d.tugas.isEmpty
            ? _kosong(Icons.assignment_outlined, 'Belum ada tugas')
            : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: _pad(d.bolehTulis),
                children: [
                  for (final t in d.tugas) ...[
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            isThreeLine: (t.deskripsi ?? '').isNotEmpty,
                            title: Text(t.judul),
                            subtitle: Text(
                              'Tenggat ${formatWaktu(t.tenggat)}'
                              '${(t.deskripsi ?? '').isEmpty ? '' : '\n${t.deskripsi}'}',
                            ),
                            trailing: _lencana(t, d.bolehTulis),
                            onTap: d.bolehTulis
                                ? () => _lihatPengumpulan(t)
                                : () => _kumpul(t),
                          ),
                          if (!d.bolehTulis)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (t.berkasNama != null)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Row(children: [
                                        const Icon(Icons.check_circle,
                                            size: 18, color: Colors.green),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Berkas terkirim: ${t.berkasNama}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ]),
                                    ),
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: (t.lewat || _sedangUnggah != null)
                                          ? null
                                          : () => _lampirkan(t),
                                      icon: _sedangUnggah == t.id
                                          ? const SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                  strokeWidth: 2),
                                            )
                                          : const Icon(Icons.upload_file),
                                      label: Text(t.lewat
                                          ? 'Tenggat sudah lewat'
                                          : _sedangUnggah == t.id
                                              ? 'Mengunggah...'
                                              : t.berkasNama != null
                                                  ? 'Ganti berkas'
                                                  : 'Unggah berkas (PDF/Word)'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (t.lampiranNama != null)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                              child: SizedBox(
                                width: double.infinity,
                                child: TextButton.icon(
                                  style: TextButton.styleFrom(
                                      alignment: Alignment.centerLeft),
                                  onPressed: () => _bukaLampiran(t),
                                  icon: const Icon(Icons.attach_file),
                                  label: Text('Lampiran: ${t.lampiranNama}',
                                      maxLines: 1, overflow: TextOverflow.ellipsis),
                                ),
                              ),
                            ),
                          if (d.bolehTulis)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              child: SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: () => _lampirkanSoal(t),
                                  icon: const Icon(Icons.upload_file),
                                  label: Text(t.lampiranNama == null
                                      ? 'Lampirkan berkas'
                                      : 'Ganti lampiran'),
                                ),
                              ),
                            ),                            
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
      );

  Widget _tabAnggota(DetailKelas d) => RefreshIndicator(
        onRefresh: _muat,
        child: d.anggota.isEmpty
            ? _kosong(Icons.people_outline, 'Belum ada anggota')
            : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  for (final a in d.anggota)
                    ListTile(
                      leading: CircleAvatar(
                        child: Text(a.nama.isEmpty ? '?' : a.nama[0]),
                      ),
                      title: Text(a.nama),
                      subtitle: a.nim == null ? null : Text(a.nim!),
                    ),
                ],
              ),
      );

  Widget _isi() {
    final d = _data;
    if (d == null) {
      if (_memuat) return const StatusMemuat();
      return StatusGalat(
        pesan: _galat ?? 'Data tidak tersedia.',
        onCoba: () {
          setState(() => _memuat = true);
          _muat();
        },
      );
    }
    return Column(
      children: [
        _header(d),
        Expanded(
          child: TabBarView(
            controller: _tab,
            children: [
              _tabPengumuman(d),
              _tabTugas(d),
              _tabAnggota(d),
              widget.materiRepo == null
                  ? const Center(child: Text('Materi tidak tersedia.'))
                  : TabMateri(
                      repo: widget.materiRepo!,
                      kelasId: widget.kelasId,
                      bolehTulis: d.bolehTulis,
                    ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bolehTulis = _data?.bolehTulis ?? false;
    return Scaffold(
      appBar: AppBar(
        title: Text(_data?.namaMk ?? 'Kelas'),
        bottom: TabBar(
          controller: _tab,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: 'Pengumuman'),
            Tab(text: 'Tugas'),
            Tab(text: 'Anggota'),
            Tab(text: 'Materi'),
          ],
        ),
      ),
      body: _isi(),
      floatingActionButton: (bolehTulis && _tab.index < 2)
          ? FloatingActionButton.extended(
              onPressed: _tab.index == 0 ? _tambahPengumuman : _tambahTugas,
              icon: const Icon(Icons.add),
              label: Text(_tab.index == 0 ? 'Pengumuman' : 'Tugas'),
            )
          : null,
    );
  }
}