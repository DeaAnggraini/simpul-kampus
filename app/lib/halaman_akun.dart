import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'akademik.dart';
import 'api_client.dart';
import 'auth_service.dart';
import 'form_profil.dart';
import 'pemuat_data.dart';
import 'umum/komponen.dart';

class HalamanAkun extends StatefulWidget {
  const HalamanAkun({super.key, required this.repo, required this.auth});
  final AkademikRepository repo;
  final AuthService auth;
  @override
  State<HalamanAkun> createState() => _HalamanAkunState();
}

class _HalamanAkunState extends State<HalamanAkun> {
  int _versi = 0; // naik satu = PemuatData dibuat ulang = data dimuat ulang
  bool _unggah = false;

  void _segarkan() => setState(() => _versi++);

  void _info(String teks) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(teks)));

  Future<void> _gantiFoto() async {
    final berkas = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800, // kecilkan di perangkat agar jauh di bawah batas 2 MB
      imageQuality: 80,
    );
    if (berkas == null) return;
    setState(() => _unggah = true);
    try {
      await widget.repo.unggahFoto(berkas.path);
      if (!mounted) return;
      _segarkan();
      _info('Foto profil diperbarui.');
    } on ApiGagal catch (e) {
      if (mounted) _info(e.pesan);
    } finally {
      if (mounted) setState(() => _unggah = false);
    }
  }

  Future<void> _ubah(ProfilLengkap p) async {
    final ok = await bukaFormProfil(context, widget.repo, p);
    if (ok == true && mounted) {
      _segarkan();
      _info('Profil diperbarui.');
    }
  }

  Widget _baris(IconData ikon, String judul, String isi) => ListTile(
    leading: Icon(ikon),
    title: Text(judul),
    subtitle: Text(isi),
  );

  Widget _keluar() => Padding(
    padding: const EdgeInsets.all(16),
    child: OutlinedButton.icon(
      onPressed: widget.auth.keluar,
      icon: const Icon(Icons.logout),
      label: const Text('Keluar'),
    ),
  );

  Widget _kepala(ProfilLengkap p) {
    final foto = (p.foto == null)
        ? null
        : NetworkImage('${widget.repo.urlFoto}?v=${p.foto}',
            headers: widget.repo.headerFoto);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(children: [
        Stack(alignment: Alignment.bottomRight, children: [
          AvatarProfil(nama: p.nama, foto: foto, radius: 48),
          if (_unggah)
            const Positioned.fill(child: CircularProgressIndicator())
          else
            IconButton.filled(
              tooltip: 'Ganti foto',
              onPressed: _gantiFoto,
              icon: const Icon(Icons.photo_camera_outlined, size: 18),
            ),
        ]),
        const SizedBox(height: 12),
        Text(p.nama, style: Theme.of(context).textTheme.titleLarge),
        Text('${p.nim} · ${p.prodi}'),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _ubah(p),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Ubah profil'),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pengguna = widget.auth.pengguna;
    if (pengguna != null && pengguna.peran != 'mahasiswa') {
      final peran =
          '${pengguna.peran[0].toUpperCase()}${pengguna.peran.substring(1)}';
      return Scaffold(
        appBar: AppBar(title: const Text('Akun')),
        body: ListView(children: [
          _baris(Icons.person_outline, 'Nama', pengguna.nama),
          _baris(Icons.badge_outlined, 'Peran', peran),
          _keluar(),
        ]),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Akun')),
      body: PemuatData<ProfilLengkap>(
        key: ValueKey(_versi),
        ambil: widget.repo.ambilProfil,
        builder: (context, p) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            _kepala(p),
            const JudulBagian('Data diri'),
            KartuDaftar(anak: [
              _baris(Icons.email_outlined, 'Email', p.email),
              _baris(Icons.phone_outlined, 'Nomor HP', p.noHp ?? '-'),
              _baris(Icons.home_outlined, 'Alamat', p.alamat ?? '-'),
            ]),
            const JudulBagian('Akademik'),
            KartuDaftar(anak: [
              _baris(Icons.apartment, 'Fakultas', p.fakultas),
              _baris(Icons.menu_book_outlined, 'Kurikulum', p.kurikulum),
              _baris(Icons.event_outlined, 'Angkatan', '${p.angkatan}'),
              _baris(Icons.supervisor_account_outlined, 'Dosen PA',
                  p.dosenPa ?? '-'),
            ]),
            _keluar(),
          ],
        ),
      ),
    );
  }
}