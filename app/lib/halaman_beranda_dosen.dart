import 'dart:typed_data';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'auth_service.dart';
import 'dosen.dart';
import 'kelas.dart';
import 'pemuat_data.dart';
import 'umum/gerak.dart';
import 'umum/komponen.dart';
import 'umum/warna.dart';

class HalamanBerandaDosen extends StatefulWidget {
  const HalamanBerandaDosen({
    super.key,
    required this.repo,
    required this.auth,
    required this.dosenRepo,
  });
  final KelasRepository repo;
  final AuthService auth;
  final DosenRepository dosenRepo;
  @override
  State<HalamanBerandaDosen> createState() => _HalamanBerandaDosenState();
}

class _HalamanBerandaDosenState extends State<HalamanBerandaDosen> {
  int _versi = 0;
  Uint8List? _foto;

  @override
  void initState() {
    super.initState();
    _muatFoto();
  }

  Future<void> _muatFoto() async {
    final f = await widget.dosenRepo.foto();
    if (mounted) setState(() => _foto = f);
  }

  Widget _kepala(int jumlahKelas, int jadwalHariIni) {
    final nama = widget.auth.pengguna?.nama ?? '';
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Palet.biruTua, Palet.biruMuda],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Palet.biruTua.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: AvatarProfil(
              nama: nama,
              foto: _foto == null ? null : MemoryImage(_foto!),
            ),            
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Halo, $nama',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold, color: Colors.white)),
              Text('$jumlahKelas kelas diampu · $jadwalHariIni jadwal hari ini',
                  style: const TextStyle(color: Colors.white)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _aksiCepat() => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(children: [
        Expanded(child: AksiCepat(ikon: Icons.groups_outlined, label: 'Kelas',
            warna: Palet.biruTua, onTap: () => context.go('/kelas'))),
        Expanded(child: AksiCepat(ikon: Icons.school_outlined, label: 'Bimbingan',
            warna: Palet.ungu, onTap: () => context.go('/akademik'))),
        Expanded(child: AksiCepat(ikon: Icons.newspaper_outlined, label: 'Berita',
            warna: Palet.oranye, onTap: () => context.go('/layanan/berita'))),
        Expanded(child: AksiCepat(ikon: Icons.person_outline, label: 'Akun',
            warna: Palet.hijau, onTap: () => context.go('/akun'))),
      ]),
    ),
  );

  ListTile _item(KelasSaya k, String sub) => ListTile(
    title: Text(k.nama),
    subtitle: Text(sub),
    isThreeLine: true,
    trailing: const Icon(Icons.chevron_right),
    onTap: () => context.go('/kelas/${k.id}'),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Beranda')),
    body: RefreshIndicator(
      onRefresh: () async {
        setState(() => _versi++);
        await _muatFoto();
      },      
      child: PemuatData<List<KelasSaya>>(
        key: ValueKey(_versi),
        ambil: widget.repo.daftar,
        builder: (context, semua) {
          final hariIni = semua.where((k) => k.hari == DateTime.now().weekday).toList()
            ..sort((a, b) => a.mulai.compareTo(b.mulai));
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _kepala(semua.length, hariIni.length).masuk(),
              const SizedBox(height: 12),
              _aksiCepat().masuk(1),
              const JudulBagian('Jadwal mengajar hari ini'),
              KartuDaftar(
                kosong: 'Tidak ada jadwal mengajar hari ini.',
                anak: [
                  for (final k in hariIni.take(3))
                    _item(k, '${k.mulai} sampai ${k.selesai} · ${k.ruang}\nKelas ${k.kelas}'),
                ],
              ).masuk(2),
              JudulBagian('Kelas yang diampu',
                  aksi: 'Lihat semua', onAksi: () => context.go('/kelas')),
              KartuDaftar(
                kosong: 'Belum ada kelas.',
                anak: [
                  for (final k in semua.take(3))
                    _item(k, '${k.jadwal}\n${k.jumlahAnggota} mahasiswa · Kelas ${k.kelas}'),
                ],
              ).masuk(3),
            ],
          );
        },
      ),
    ),
  );
}