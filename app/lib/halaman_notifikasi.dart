import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'kelas.dart' show formatWaktu;
import 'notifikasi.dart';
import 'umum/status.dart';

class HalamanNotifikasi extends StatefulWidget {
  const HalamanNotifikasi({super.key, required this.repo});
  final NotifikasiRepository repo;
  @override
  State<HalamanNotifikasi> createState() => _HalamanNotifikasiState();
}

class _HalamanNotifikasiState extends State<HalamanNotifikasi> {
  List<Notifikasi>? _daftar;
  String? _galat;
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final d = await widget.repo.daftar();
      if (!mounted) return;
      setState(() {
        _daftar = d;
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

  Future<void> _buka(Notifikasi n) async {
    if (!n.dibaca) {
      try {
        await widget.repo.tandaiBaca(n.id);
        if (!mounted) return;
        setState(
          () => _daftar = [
            for (final x in _daftar ?? const <Notifikasi>[])
              x.id == n.id ? x.sudahDibaca() : x,
          ],
        );
      } on ApiGagal catch (e) {
        _info(e.pesan);
        return;
      }
    }
    final kelasId = n.kelasId;
    if (kelasId != null && mounted) context.go('/kelas/$kelasId');
  }

  Future<void> _tandaiSemua() async {
    try {
      await widget.repo.tandaiSemua();
      await _muat();
    } on ApiGagal catch (e) {
      _info(e.pesan);
    }
  }

  Widget _badan() {
    final daftar = _daftar;
    if (daftar == null) {
      if (_memuat) return const StatusMemuat();
      return StatusGalat(
        pesan: _galat ?? 'Data tidak tersedia.',
        onCoba: () {
          setState(() => _memuat = true);
          _muat();
        },
      );
    }
    final w = Theme.of(context).colorScheme;
    return RefreshIndicator(
      onRefresh: _muat,
      child: daftar.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(
                  height: 360,
                  child: StatusKosong(
                    ikon: Icons.notifications_none,
                    judul: 'Belum ada notifikasi',
                    saran: 'Pengumuman dan tugas baru akan muncul di sini.',
                  ),
                ),
              ],
            )
          : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                for (final n in daftar) ...[
                  Card(
                    // yang belum dibaca diberi warna latar
                    color: n.dibaca ? null : w.primaryContainer,
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: w.secondaryContainer,
                        child: Icon(
                          n.jenis == 'tugas'
                              ? Icons.assignment_outlined
                              : Icons.campaign_outlined,
                          color: w.onSecondaryContainer,
                        ),
                      ),
                      title: Text(
                        n.judul,
                        style: TextStyle(
                          fontWeight: n.dibaca
                              ? FontWeight.normal
                              : FontWeight.bold,
                        ),
                      ),
                      subtitle: Text('${n.isi}\n${formatWaktu(n.dibuat)}'),
                      isThreeLine: true,
                      trailing: n.dibaca
                          ? null
                          : Icon(Icons.circle, size: 10, color: w.primary),
                      onTap: () => _buka(n),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          IconButton(
            tooltip: 'Tandai semua dibaca',
            onPressed: _tandaiSemua,
            icon: const Icon(Icons.done_all),
          ),
          IconButton(
            tooltip: 'Atur notifikasi per kelas',
            onPressed: () => context.push('/notifikasi/pengaturan'),
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: _badan(),
    );
  }
}