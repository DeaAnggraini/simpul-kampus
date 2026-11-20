import 'package:material_ui/material_ui.dart';

import 'umum/status.dart';

class HalamanKhusus extends StatelessWidget {
  const HalamanKhusus({super.key, required this.judul, required this.peran});
  final String judul;
  final Set<String> peran;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(judul)),
      body: StatusKosong(
        ikon: Icons.lock_outline,
        judul: 'Halaman ini tidak tersedia untuk akun Anda',
        saran: 'Halaman ini hanya untuk ${peran.join(' dan ')}.',
      ),
    );
  }
}