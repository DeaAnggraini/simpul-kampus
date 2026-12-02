import 'package:material_ui/material_ui.dart';

import 'akademik.dart';
import 'api_client.dart';

/// Lembar ubah profil. Mengembalikan true bila tersimpan.
Future<bool?> bukaFormProfil(
  BuildContext context,
  AkademikRepository repo,
  ProfilLengkap p,
) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _FormProfil(repo: repo, p: p),
);

class _FormProfil extends StatefulWidget {
  const _FormProfil({required this.repo, required this.p});
  final AkademikRepository repo;
  final ProfilLengkap p;
  @override
  State<_FormProfil> createState() => _FormProfilState();
}

class _FormProfilState extends State<_FormProfil> {
  final _kunci = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.p.nama);
  late final _hp = TextEditingController(text: widget.p.noHp ?? '');
  late final _alamat = TextEditingController(text: widget.p.alamat ?? '');
  bool _simpan = false;
  String? _galat;

  @override
  void dispose() {
    _nama.dispose();
    _hp.dispose();
    _alamat.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!_kunci.currentState!.validate()) return;
    setState(() {
      _simpan = true;
      _galat = null;
    });
    try {
      await widget.repo.ubahProfil(
        nama: _nama.text.trim(),
        noHp: _hp.text.trim(),
        alamat: _alamat.text.trim(),
      );
      if (mounted) Navigator.pop(context, true);
    } on ApiGagal catch (e) {
      if (mounted) setState(() => _galat = e.pesan);
    } finally {
      if (mounted) setState(() => _simpan = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      16, 0, 16, MediaQuery.of(context).viewInsets.bottom + 16),
    child: Form(
      key: _kunci,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Ubah profil', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nama,
              decoration: const InputDecoration(
                  labelText: 'Nama', border: OutlineInputBorder()),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _hp,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                  labelText: 'Nomor HP', border: OutlineInputBorder()),
              validator: (v) {
                final s = (v ?? '').trim();
                return s.isEmpty || RegExp(r'^\+?[0-9]{8,15}$').hasMatch(s)
                    ? null
                    : 'Contoh: 081234567890';
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _alamat,
              maxLines: 2,
              maxLength: 255,
              decoration: const InputDecoration(
                  labelText: 'Alamat', border: OutlineInputBorder()),
            ),
            if (_galat != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(_galat!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            FilledButton(
              onPressed: _simpan ? null : _kirim,
              child: Text(_simpan ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    ),
  );
}