import 'package:material_ui/material_ui.dart';

import 'akademik.dart';
import 'auth_service.dart';
import 'pemuat_data.dart';

class HalamanAkun extends StatelessWidget {
  const HalamanAkun({super.key, required this.repo, required this.auth});
  final AkademikRepository repo;
  final AuthService auth;

  Widget _kepala(BuildContext context, String nama, String sub) {
    final t = Theme.of(context);
    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: t.colorScheme.primaryContainer,
          child: Text(
            nama.isEmpty ? '?' : nama[0].toUpperCase(),
            style: t.textTheme.headlineMedium
                ?.copyWith(color: t.colorScheme.onPrimaryContainer),
          ),
        ),
        const SizedBox(height: 12),
        Text(nama,
            style: t.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text(sub,
            style: t.textTheme.bodyMedium
                ?.copyWith(color: t.colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center),
      ],
    );
  }

  Widget _baris(IconData ikon, String judul, String isi) =>
      ListTile(leading: Icon(ikon), title: Text(judul), subtitle: Text(isi));

  Widget _kartu(List<Widget> isi) => Card(
        child: Column(
          children: [
            for (var i = 0; i < isi.length; i++) ...[
              if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
              isi[i],
            ],
          ],
        ),
      );

  Future<void> _konfirmasiKeluar(BuildContext context) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Anda perlu masuk lagi untuk memakai aplikasi.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ya == true) auth.keluar();
  }

  Widget _keluar(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16),
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: () => _konfirmasiKeluar(context),
          icon: const Icon(Icons.logout),
          label: const Text('Keluar'),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final pengguna = auth.pengguna;
    if (pengguna != null && pengguna.peran != 'mahasiswa') {
      final peran =
          '${pengguna.peran[0].toUpperCase()}${pengguna.peran.substring(1)}';
      return Scaffold(
        appBar: AppBar(title: const Text('Akun')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _kepala(context, pengguna.nama, peran),
            const SizedBox(height: 24),
            _kartu([
              _baris(Icons.person_outline, 'Nama', pengguna.nama),
              _baris(Icons.badge_outlined, 'Peran', peran),
            ]),
            _keluar(context),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Akun')),
      body: PemuatData<ProfilLengkap>(
        ambil: repo.ambilProfil,
        builder: (context, p) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            _kepala(context, p.nama, '${p.nim} · ${p.prodi}'),
            const SizedBox(height: 24),
            _kartu([
              _baris(Icons.email_outlined, 'Email', p.email),
              _baris(Icons.apartment, 'Fakultas', p.fakultas),
              _baris(Icons.school_outlined, 'Program studi', p.prodi),
              _baris(Icons.menu_book_outlined, 'Kurikulum', p.kurikulum),
              _baris(Icons.event_outlined, 'Angkatan', '${p.angkatan}'),
              _baris(Icons.supervisor_account_outlined, 'Dosen PA',
                  p.dosenPa ?? '-'),
            ]),
            _keluar(context),
          ],
        ),
      ),
    );
  }
}