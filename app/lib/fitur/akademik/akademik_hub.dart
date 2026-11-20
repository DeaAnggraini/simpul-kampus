import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class _MenuAkademik {
  const _MenuAkademik(this.ikon, this.judul, this.sub, this.path);
  final IconData ikon;
  final String judul;
  final String sub;
  final String path;
}

class AkademikHub extends StatelessWidget {
  const AkademikHub({super.key});

  static const _menu = [
    _MenuAkademik(Icons.edit_note, 'Pengisian KRS',
        'Pilih kelas semester ini dan cek bentrok', '/akademik/krs'),
    _MenuAkademik(Icons.grading, 'Kartu Hasil Studi (KHS)',
        'Nilai per semester', '/akademik/khs'),
    _MenuAkademik(Icons.show_chart, 'Riwayat IPS dan IPK',
        'Perkembangan tiap semester', '/akademik/riwayat'),
    _MenuAkademik(Icons.flag_outlined, 'Pelacak Kelulusan',
        'SKS terkumpul dan mata kuliah wajib', '/akademik/kelulusan'),
    _MenuAkademik(Icons.calculate_outlined, 'Simulasi IP Target',
        'Hitung IPS yang dibutuhkan', '/akademik/simulasi'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Akademik')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _menu.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final m = _menu[i];
          return Card(
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Icon(m.ikon),
              title: Text(m.judul),
              subtitle: Text(m.sub),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(m.path),
            ),
          );
        },
      ),
    );
  }
}