import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'pemuat_data.dart';
import 'umum/komponen.dart';

class Syarat {
  const Syarat(this.nama, this.detail, this.ok);
  final String nama, detail;
  final bool ok;
}

class Pendaftaran {
  const Pendaftaran(this.status, this.catatan);
  final String status; // diajukan | valid | ditolak
  final String? catatan;
}

class DataWisuda {
  const DataWisuda(this.syarat, this.memenuhi, this.pendaftaran);
  final List<Syarat> syarat;
  final bool memenuhi;
  final Pendaftaran? pendaftaran;
}

class WisudaRepository {
  WisudaRepository(this._api);
  final ApiClient _api;

  Future<DataWisuda> ambil() async {
    final j = await _api.kirim('GET', 'wisuda.php');
    final p = j['pendaftaran'] as Map<String, dynamic>?;
    return DataWisuda(
      [
        for (final s in j['syarat'] as List)
          Syarat(
            (s as Map<String, dynamic>)['nama'] as String,
            s['detail'] as String,
            s['ok'] == true,
          ),
      ],
      j['memenuhi'] == true,
      p == null ? null : Pendaftaran(p['status'] as String, p['catatan'] as String?),
    );
  }

  Future<void> daftar() => _api.kirim('POST', 'wisuda.php');
}

class HalamanWisuda extends StatefulWidget {
  const HalamanWisuda({super.key, required this.repo});
  final WisudaRepository repo;
  @override
  State<HalamanWisuda> createState() => _HalamanWisudaState();
}

class _HalamanWisudaState extends State<HalamanWisuda> {
  int _versi = 0;
  bool _sibuk = false;

  Future<void> _daftar() async {
    setState(() => _sibuk = true);
    try {
      await widget.repo.daftar();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Pendaftaran terkirim.')));
      setState(() => _versi++);
    } on ApiGagal catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.pesan)));
      }
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Pendaftaran wisuda')),
      body: PemuatData<DataWisuda>(
        key: ValueKey(_versi),
        ambil: widget.repo.ambil,
        builder: (context, d) {
          final p = d.pendaftaran;
          final bolehDaftar = d.memenuhi && (p == null || p.status == 'ditolak');
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (p != null)
                Card(
                  margin: EdgeInsets.zero,
                  color: switch (p.status) {
                    'valid' => w.primaryContainer,
                    'ditolak' => w.errorContainer,
                    _ => w.secondaryContainer,
                  },
                  child: ListTile(
                    title: Text(switch (p.status) {
                      'valid' => 'Pendaftaran valid',
                      'ditolak' => 'Pendaftaran ditolak',
                      _ => 'Menunggu validasi',
                    }),
                    subtitle: p.catatan == null ? null : Text(p.catatan!),
                  ),
                ),
              const JudulBagian('Syarat'),
              KartuDaftar(anak: [
                for (final s in d.syarat)
                  ListTile(
                    leading: Icon(s.ok ? Icons.check_circle : Icons.cancel,
                        color: s.ok ? w.primary : w.error),
                    title: Text(s.nama),
                    subtitle: Text(s.detail),
                  ),
              ]),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: (_sibuk || !bolehDaftar) ? null : _daftar,
                icon: const Icon(Icons.school_outlined),
                label: Text(_sibuk ? 'Mengirim...' : 'Daftar wisuda'),
              ),
              if (!d.memenuhi && p == null)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Penuhi semua syarat untuk dapat mendaftar.',
                      textAlign: TextAlign.center),
                ),
            ],
          );
        },
      ),
    );
  }
}