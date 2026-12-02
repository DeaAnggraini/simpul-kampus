import 'format.dart';

import 'dart:async';
import 'dart:typed_data';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'berita.dart';
import 'hari_ini.dart';
import 'kelas.dart' show formatWaktu;
import 'umum/komponen.dart';
import 'umum/gerak.dart';
import 'umum/warna.dart';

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
  String? _galat;
  bool _memuat = true;
  bool _sibuk = false; // cegah permintaan bertumpuk
  Timer? _timer;
  Uint8List? _foto;

  @override
  void initState() {
    super.initState();
    _muat();
    _muatFoto();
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
      if (mounted && _data == null) setState(() => _galat = e.pesan);
    } finally {
      _sibuk = false;
      if (mounted) setState(() => _memuat = false);
    }
  }

  Future<void> _muatFoto() async {
    final f = await widget.repo.foto();
    if (mounted) setState(() => _foto = f);
  }

  Future<void> _bukaNotifikasi() async {
    await context.push('/notifikasi');
    _muat();
  }

  Widget _kepala(HariIni d) {
    final t = Theme.of(context);
    final r = d.ringkasan;
    final adaKabar = r.pengumuman + r.tugas > 0;
    const putih = Colors.white;
    final bentuk = BorderRadius.circular(24);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Palet.biruTua, Palet.biruMuda],
        ),
        borderRadius: bentuk,
        boxShadow: [
          BoxShadow(
            color: Palet.biruTua.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: bentuk,
          onTap: _bukaNotifikasi,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(color: putih, shape: BoxShape.circle),
                  child: AvatarProfil(
                      nama: d.nama,
                      foto: _foto == null ? null : MemoryImage(_foto!),
                    ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Halo, ${d.nama}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold, color: putih)),
                    Text('IPK ${d.ipk.toStringAsFixed(2)} · ${d.sks} SKS',
                        style: const TextStyle(color: putih)),
                  ]),
                ),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                const Icon(Icons.today, size: 18, color: putih),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    adaKabar
                        ? '${r.pengumuman} pengumuman dan ${r.tugas} tugas baru. '
                            '${r.belumDibaca} notifikasi belum dibaca.'
                        : 'Tidak ada kabar baru. ${r.belumDibaca} notifikasi belum dibaca.',
                    style: const TextStyle(color: putih),
                  ),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _aksiCepat() => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(children: [
        Expanded(child: AksiCepat(ikon: Icons.edit_note, label: 'KRS',
            warna: Palet.biruTua, onTap: () => context.go('/akademik/krs'))),
        Expanded(child: AksiCepat(ikon: Icons.grading, label: 'KHS',
            warna: Palet.ungu, onTap: () => context.go('/akademik/khs'))),
        Expanded(child: AksiCepat(ikon: Icons.payments_outlined, label: 'Keuangan',
            warna: Palet.oranye, onTap: () => context.go('/layanan/keuangan'))),
        Expanded(child: AksiCepat(ikon: Icons.local_library_outlined, label: 'Pustaka',
            warna: Palet.hijau, onTap: () => context.go('/layanan/perpustakaan'))),
      ]),
    ),
  );

  Widget _isi(HariIni d) {
    final err = Theme.of(context).colorScheme.error;
    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([_muat(), _muatFoto()]);
      },
        child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _kepala(d).masuk(),
          const SizedBox(height: 12),
          _aksiCepat().masuk(1),
          const JudulBagian('Jadwal hari ini'),
          KartuDaftar(
            kosong: 'Tidak ada jadwal hari ini.',
            anak: [
              for (final j in d.jadwal.take(3))
                ListTile(
                  title: Text(j.nama),
                  subtitle: Text('${j.mulai} sampai ${j.selesai} · ${j.ruang}\n${j.dosen}'),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/kelas/${j.kelasId}'),
                ),
            ],
          ).masuk(2),
          const JudulBagian('Tugas yang perlu dikerjakan'),
          KartuDaftar(
            kosong: 'Semua tugas sudah dikumpulkan.',
            anak: [
              for (final t in d.tugas.take(3))
                ListTile(
                  leading: Icon(Icons.assignment_outlined,
                      color: t.sisaJam < 24 ? err : null),
                  title: Text(t.judul),
                  subtitle: Text('${t.matakuliah} · tenggat ${formatWaktu(t.tenggat)}'),
                  trailing: Text(sisaWaktu(t.sisaJam),
                      style: TextStyle(color: t.sisaJam < 24 ? err : null)),
                  onTap: () => context.go('/kelas/${t.kelasId}'),
                ),
            ],
          ).masuk(3),
          if (d.tagihan.isNotEmpty) ...[
            JudulBagian('Tagihan',
                aksi: 'Lihat semua', onAksi: () => context.go('/layanan/keuangan')),
            KartuDaftar(anak: [
              for (final t in d.tagihan.take(3))
                ListTile(
                  leading: Icon(Icons.receipt_long_outlined,
                      color: t.terlambat ? err : null),
                  title: Text('${t.jenis} · ${t.nominal.rupiah}'),
                  subtitle: Text('Jatuh tempo ${formatWaktu(t.jatuhTempo)}'),
                  trailing: t.terlambat
                      ? Text('Terlambat', style: TextStyle(color: err))
                      : null,
                  onTap: () => context.go('/layanan/keuangan'),
                ),
            ]).masuk(4),
          ],
          if (d.buku.isNotEmpty) ...[
            JudulBagian('Buku perpustakaan',
                aksi: 'Lihat semua',
                onAksi: () => context.go('/layanan/perpustakaan?tab=1')),
            KartuDaftar(anak: [
              for (final b in d.buku.take(3))
                ListTile(
                  leading: Icon(Icons.menu_book_outlined,
                      color: b.terlambat ? err : null),
                  title: Text(b.judul),
                  subtitle: Text('Jatuh tempo ${formatWaktu(b.jatuhTempo)}'),
                  trailing: Text(b.terlambat ? 'Terlambat' : sisaWaktu(b.sisaJam),
                      style: TextStyle(color: b.terlambat ? err : null)),
                  onTap: () => context.go('/layanan/perpustakaan?tab=1'),
                ),
            ]).masuk(5),
          ],
          const JudulBagian('Informasi kampus'),
          KartuDaftar(
            kosong: 'Belum ada informasi.',
            anak: [
              for (final i in d.info.take(3))
                ListTile(title: Text(i.judul), subtitle: Text(i.isi)),
            ],
          ).masuk(6),
        ],
      ),
    );
  }

  Widget _badan() {
    final d = _data;
    if (d != null) return _isi(d);
    if (_memuat) return const Center(child: CircularProgressIndicator());
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.cloud_off, size: 48),
          const SizedBox(height: 12),
          Text(_galat ?? 'Data tidak tersedia.', textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              setState(() => _memuat = true);
              _muat();
            },
            child: const Text('Coba lagi'),
          ),
        ]),
      ),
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