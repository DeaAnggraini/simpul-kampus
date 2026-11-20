import 'format.dart';

import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'berita.dart';
import 'hari_ini.dart';
import 'kelas.dart' show formatWaktu;
import 'umum/komponen.dart';
import 'umum/status.dart';

class HalamanHariIni extends StatefulWidget {
  const HalamanHariIni({
    super.key,
    required this.repo,
    required this.beritaRepo,
  });
  final HariIniRepository repo;
  final BeritaRepository beritaRepo;
  @override
  State<HalamanHariIni> createState() => _HalamanHariIniState();
}

class _HalamanHariIniState extends State<HalamanHariIni> {
  HariIni? _data;
  DaftarBerita? _berita;
  String? _galat;
  bool _memuat = true;
  bool _sibuk = false; // cegah permintaan bertumpuk
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _muat();
    _muatBerita();
    // Polling ringan: kabar baru tampil tanpa menarik layar
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _muat());
  }

  @override
  void dispose() {
    _timer?.cancel(); // wajib: hentikan polling saat halaman ditutup
    super.dispose();
  }

  Future<void> _muat() async {
    if (_sibuk) return;
    _sibuk = true;
    try {
      final d = await widget.repo.ambil();
      if (!mounted) return;
      setState(() {
        _data = d;
        _galat = null;
      });
    } on ApiGagal catch (e) {
      // Bila polling gagal, data lama tetap tampil
      if (mounted && _data == null) setState(() => _galat = e.pesan);
    } finally {
      _sibuk = false;
      if (mounted) setState(() => _memuat = false);
    }
  }

  /// Berita bersifat pelengkap: bila gagal, bagiannya disembunyikan saja.
  Future<void> _muatBerita() async {
    try {
      final b = await widget.beritaRepo.daftar(cari: '', kategori: null);
      if (mounted) setState(() => _berita = b);
    } on ApiGagal {
      // diabaikan
    }
  }

  Future<void> _segarkan() async {
    await Future.wait([_muat(), _muatBerita()]);
  }

  Future<void> _bukaNotifikasi() async {
    await context.push('/notifikasi');
    _muat(); // segarkan lencana setelah kembali
  }

  Widget _judul(String teks, {Widget? aksi}) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
    child: Row(
      children: [
        Expanded(
          child: Text(teks, style: Theme.of(context).textTheme.titleMedium),
        ),
        ?aksi,
      ],
    ),
  );

  Widget _kosong(String teks) => Card(child: ListTile(title: Text(teks)));

  Widget _aksiCepat() => Row(
    children: [
      Expanded(
        child: AksiCepat(
          ikon: Icons.edit_note,
          label: 'KRS',
          onTap: () => context.go('/akademik/krs'),
        ),
      ),
      Expanded(
        child: AksiCepat(
          ikon: Icons.grading,
          label: 'KHS',
          onTap: () => context.go('/akademik/khs'),
        ),
      ),
      Expanded(
        child: AksiCepat(
          ikon: Icons.qr_code_2,
          label: 'Kartu',
          onTap: () => context.go('/layanan/kartu'),
        ),
      ),
      Expanded(
        child: AksiCepat(
          ikon: Icons.local_library_outlined,
          label: 'Pustaka',
          onTap: () => context.go('/layanan/perpustakaan'),
        ),
      ),
    ],
  );

  /// Carousel horizontal berita terbaru (maksimal 5).
  Widget _carouselBerita(DaftarBerita b) {
    final t = Theme.of(context);
    final daftar = b.data.take(5).toList();
    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: daftar.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final n = daftar[i];
          return SizedBox(
            width: 260,
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.go('/layanan/berita/${n.id}'),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${n.kategori} · ${formatWaktu(n.dibuat)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.textTheme.labelMedium?.copyWith(
                          color: t.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        n.judul,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Text(
                          n.ringkas,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: t.textTheme.bodySmall?.copyWith(
                            color: t.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _isi(HariIni d) {
    final skema = Theme.of(context).colorScheme;
    final r = d.ringkasan;
    final adaKabar = r.pengumuman + r.tugas > 0;
    final berita = _berita;
    return RefreshIndicator(
      onRefresh: _segarkan,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Halo, ${d.nama}',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          RingkasanAngka(
            item: [
              (d.ipk.toStringAsFixed(2), 'IPK'),
              ('${d.sks}', 'SKS bernilai'),
            ],
          ),
          const SizedBox(height: 12),
          _aksiCepat(),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.today),
              title: const Text('Ringkasan 24 jam terakhir'),
              subtitle: Text(
                adaKabar
                    ? '${r.pengumuman} pengumuman dan ${r.tugas} tugas baru. '
                          '${r.belumDibaca} notifikasi belum dibaca.'
                    : 'Tidak ada kabar baru. ${r.belumDibaca} notifikasi belum dibaca.',
              ),
              isThreeLine: true,
              onTap: _bukaNotifikasi,
            ),
          ),
          _judul('Jadwal hari ini'),
          if (d.jadwal.isEmpty) _kosong('Tidak ada jadwal hari ini.'),
          for (final j in d.jadwal)
            Card(
              child: ListTile(
                title: Text(j.nama),
                subtitle: Text(
                  '${j.mulai} sampai ${j.selesai} · ${j.ruang}\n${j.dosen}',
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go('/kelas/${j.kelasId}'),
              ),
            ),
          _judul('Tugas yang perlu dikerjakan'),
          if (d.tugas.isEmpty) _kosong('Semua tugas sudah dikumpulkan.'),
          for (final t in d.tugas)
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.assignment_outlined,
                  color: t.sisaJam < 24 ? skema.error : null,
                ),
                title: Text(t.judul),
                subtitle: Text(
                  '${t.matakuliah} · tenggat ${formatWaktu(t.tenggat)}',
                ),
                trailing: Text(
                  sisaWaktu(t.sisaJam),
                  style: TextStyle(color: t.sisaJam < 24 ? skema.error : null),
                ),
                onTap: () => context.go('/kelas/${t.kelasId}'),
              ),
            ),
          if (d.tagihan.isNotEmpty) ...[
            _judul('Tagihan'),
            for (final t in d.tagihan)
              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.receipt_long_outlined,
                    color: t.terlambat ? skema.error : null,
                  ),
                  title: Text('${t.jenis} · ${t.nominal.rupiah}'),
                  subtitle: Text('Jatuh tempo ${formatWaktu(t.jatuhTempo)}'),
                  trailing: t.terlambat
                      ? Text('Terlambat', style: TextStyle(color: skema.error))
                      : null,
                  onTap: () => context.go('/layanan/keuangan'),
                ),
              ),
          ],
          if (d.buku.isNotEmpty) ...[
            _judul('Buku perpustakaan'),
            for (final b in d.buku)
              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.menu_book_outlined,
                    color: b.terlambat ? skema.error : null,
                  ),
                  title: Text(b.judul),
                  subtitle: Text('Jatuh tempo ${formatWaktu(b.jatuhTempo)}'),
                  trailing: Text(
                    b.terlambat ? 'Terlambat' : sisaWaktu(b.sisaJam),
                    style: TextStyle(color: b.terlambat ? skema.error : null),
                  ),
                  onTap: () => context.go('/layanan/perpustakaan?tab=1'),
                ),
              ),
          ],
          if (berita != null && berita.data.isNotEmpty) ...[
            _judul(
              'Berita terbaru',
              aksi: TextButton(
                onPressed: () => context.go('/layanan/berita'),
                child: const Text('Lihat semua'),
              ),
            ),
            _carouselBerita(berita),
          ],
          _judul('Informasi kampus'),
          if (d.info.isEmpty) _kosong('Belum ada informasi.'),
          for (final i in d.info)
            Card(
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                key: ValueKey('info-${i.dibuat}-${i.judul}'),
                shape: const Border(),
                collapsedShape: const Border(),
                leading: const Icon(Icons.campaign_outlined),
                title: Text(i.judul, maxLines: 2, overflow: TextOverflow.ellipsis),
                subtitle: Text(formatWaktu(i.dibuat)),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(i.isi)],
              ),
            ),
        ],
      ),
    );
  }

  Widget _badan() {
    final d = _data;
    if (d != null) return _isi(d);
    if (_memuat) return const StatusMemuat();
    return StatusGalat(
      pesan: _galat ?? 'Data tidak tersedia.',
      onCoba: () {
        setState(() => _memuat = true);
        _muat();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final belum = _data?.ringkasan.belumDibaca ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
        actions: [
          IconButton(
            tooltip: 'Notifikasi',
            onPressed: _bukaNotifikasi,
            icon: Badge.count(
              count: belum,
              isLabelVisible: belum > 0,
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        ],
      ),
      body: _badan(),
    );
  }
}