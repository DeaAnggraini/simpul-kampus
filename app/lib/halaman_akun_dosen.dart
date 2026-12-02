import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'auth_service.dart';
import 'dosen.dart';
import 'pemuat_data.dart';
import 'umum/komponen.dart';

class HalamanAkunDosen extends StatefulWidget {
  const HalamanAkunDosen({super.key, required this.repo, required this.auth});
  final DosenRepository repo;
  final AuthService auth;
  @override
  State<HalamanAkunDosen> createState() => _HalamanAkunDosenState();
}

class _HalamanAkunDosenState extends State<HalamanAkunDosen> {
  int _versi = 0;

  void _info(String teks) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<(ProfilDosen, Uint8List?)> _ambil() async {
    final p = await widget.repo.profil();
    return (p, p.adaFoto ? await widget.repo.foto() : null);
  }

  Future<void> _gantiFoto() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (x == null || !mounted) return;
    try {
      await widget.repo.unggahFoto(x.path);
      _info('Foto diperbarui.');
      if (mounted) setState(() => _versi++);
    } on ApiGagal catch (e) {
      _info(e.pesan);
    }
  }

  Future<void> _ubah(ProfilDosen p) async {
    final h = await showDialog<({String noHp, String alamat, String bidang})>(
      context: context,
      builder: (_) => _FormProfil(p),
    );
    if (h == null || !mounted) return;
    try {
      await widget.repo.ubah(noHp: h.noHp, alamat: h.alamat, bidang: h.bidang);
      _info('Profil diperbarui.');
      if (mounted) setState(() => _versi++);
    } on ApiGagal catch (e) {
      _info(e.pesan);
    }
  }

  Widget _baris(IconData ikon, String judul, String? isi) => ListTile(
    leading: Icon(ikon),
    title: Text(judul),
    subtitle: Text(isi == null || isi.isEmpty ? '-' : isi),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Akun')),
    body: PemuatData<(ProfilDosen, Uint8List?)>(
      key: ValueKey(_versi),
      ambil: _ambil,
      builder: (context, d) {
        final (p, foto) = d;
        final w = Theme.of(context).colorScheme;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Center(
              child: Stack(children: [
                AvatarProfil(
                  nama: p.nama,
                  radius: 48,
                  foto: foto == null ? null : MemoryImage(foto),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Material(
                    color: w.primary,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _gantiFoto,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Icon(Icons.photo_camera, size: 18, color: w.onPrimary),
                      ),
                    ),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(p.nama,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ),
            Center(child: Text('NIP ${p.nip ?? '-'}')),
            const SizedBox(height: 12),
            Center(
              child: OutlinedButton.icon(
                onPressed: () => _ubah(p),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Ubah profil'),
              ),
            ),
            const JudulBagian('Data diri'),
            KartuDaftar(anak: [
              _baris(Icons.email_outlined, 'Email', p.email),
              _baris(Icons.phone_outlined, 'Nomor HP', p.noHp),
              _baris(Icons.home_outlined, 'Alamat', p.alamat),
            ]),
            const JudulBagian('Kepegawaian'),
            KartuDaftar(anak: [
              _baris(Icons.badge_outlined, 'NIP', p.nip),
              _baris(Icons.account_circle_outlined, 'Nomor induk (login)', p.idDosen),
              _baris(Icons.workspace_premium_outlined, 'Jabatan', p.jabatan),
              _baris(Icons.psychology_outlined, 'Bidang keahlian', p.bidang),
            ]),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: widget.auth.keluar,
              icon: const Icon(Icons.logout),
              label: const Text('Keluar'),
            ),
          ],
        );
      },
    ),
  );
}

class _FormProfil extends StatefulWidget {
  const _FormProfil(this.p);
  final ProfilDosen p;
  @override
  State<_FormProfil> createState() => _FormProfilState();
}

class _FormProfilState extends State<_FormProfil> {
  late final _hp = TextEditingController(text: widget.p.noHp ?? '');
  late final _alamat = TextEditingController(text: widget.p.alamat ?? '');
  late final _bidang = TextEditingController(text: widget.p.bidang ?? '');

  @override
  void dispose() {
    _hp.dispose();
    _alamat.dispose();
    _bidang.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Ubah profil'),
    content: SingleChildScrollView(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(
          controller: _hp,
          keyboardType: TextInputType.phone,
          maxLength: 15,
          decoration: const InputDecoration(labelText: 'Nomor HP'),
        ),
        TextField(
          controller: _alamat,
          maxLength: 200,
          decoration: const InputDecoration(labelText: 'Alamat'),
        ),
        TextField(
          controller: _bidang,
          maxLength: 100,
          decoration: const InputDecoration(labelText: 'Bidang keahlian'),
        ),
      ]),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
      FilledButton(
        onPressed: () => Navigator.pop(context, (
          noHp: _hp.text.trim(),
          alamat: _alamat.text.trim(),
          bidang: _bidang.text.trim(),
        )),
        child: const Text('Simpan'),
      ),
    ],
  );
}