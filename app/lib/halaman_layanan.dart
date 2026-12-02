import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class HalamanLayanan extends StatelessWidget {
  const HalamanLayanan({super.key, this.mahasiswa = true, this.peran = 'mahasiswa'});
  final bool mahasiswa;
  final String peran;

  Widget _menu(
    BuildContext context,
    IconData ikon,
    String judul,
    String keterangan,
    String tujuan,
  ) {
    final w = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: w.secondaryContainer,
          child: Icon(ikon, color: w.onSecondaryContainer),
        ),
        title: Text(judul),
        subtitle: Text(keterangan),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(tujuan),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftar = <Widget>[
      if (mahasiswa) ...[
        _menu(context, Icons.account_balance_wallet_outlined, 'Keuangan',
            'Tagihan dan riwayat pembayaran', '/layanan/keuangan'),
        _menu(context, Icons.local_library_outlined, 'Perpustakaan',
            'Cari buku, pinjaman, dan denda', '/layanan/perpustakaan'),
        _menu(context, Icons.qr_code_2, 'Kartu Anggota',
            'Kode QR perpustakaan', '/layanan/kartu'),
      ],
          if (peran == 'admin')
            _menu(context, Icons.verified_outlined, 'Validasi Wisuda',
                'Pendaftaran wisuda mahasiswa', '/layanan/wisuda-admin'),
            _menu(context, Icons.newspaper_outlined, 'Berita Kampus',
                'Informasi dan pengumuman kampus', '/layanan/berita'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Layanan')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: daftar.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, i) => daftar[i],
      ),
    );
  }
}