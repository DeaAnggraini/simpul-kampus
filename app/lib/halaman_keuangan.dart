import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import 'cara_bayar.dart';
import 'format.dart';
import 'keuangan.dart';
import 'kelas.dart' show formatWaktu;
import 'kuitansi_pdf.dart';
import 'pemuat_data.dart';

class HalamanKeuangan extends StatefulWidget {
  const HalamanKeuangan({super.key, required this.repo});
  final KeuanganRepository repo;
  @override
  State<HalamanKeuangan> createState() => _HalamanKeuanganState();
}

class _HalamanKeuanganState extends State<HalamanKeuangan> {
  int _versi = 0; // naik satu = data dimuat ulang

  void _info(String teks) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(teks)));

  Future<void> _bayar(Tagihan x) async {
    final ok = await bukaCaraBayar(context, x, widget.repo);
    if (ok == true && mounted) {
      setState(() => _versi++);
      _info('Pembayaran simulasi tercatat.');
    }
  }

  Future<void> _kuitansi(Keuangan k, Tagihan x) async {
    try {
      await Printing.layoutPdf(
        name: 'Kuitansi_${x.kodeBayar}',
        onLayout: (_) => buatKuitansi(t: x, nama: k.nama ?? '-', nim: k.nim ?? '-'),
      );
    } on Exception {
      if (mounted) _info('Gagal membuat kuitansi.');
    }
  }

  Widget _judul(BuildContext context, String teks) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
    child: Text(teks, style: Theme.of(context).textTheme.titleMedium),
  );

  @override
  Widget build(BuildContext context) {
    final w = Theme.of(context).colorScheme;
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Keuangan')),
      body: PemuatData<Keuangan>(
        key: ValueKey(_versi),
        ambil: widget.repo.ambil,
        builder: (context, k) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: k.belum.isEmpty ? w.primaryContainer : w.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      k.belum.isEmpty ? 'Tidak ada tagihan' : 'Belum lunas',
                      style: t.textTheme.labelLarge?.copyWith(
                        color: k.belum.isEmpty ? w.onPrimaryContainer : w.onErrorContainer,
                      ),
                    ),
                    if (k.belum.isNotEmpty)
                      Text(
                        k.totalBelum.rupiah,
                        style: t.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: w.onErrorContainer,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      'Ketuk tagihan untuk melihat cara bayar. Pembayaran di prototipe ini hanya simulasi.',
                      style: t.textTheme.bodySmall?.copyWith(
                        color: k.belum.isEmpty ? w.onPrimaryContainer : w.onErrorContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _judul(context, 'Belum lunas (${k.belum.length})'),
            if (k.belum.isEmpty)
              const Card(child: ListTile(title: Text('Semua tagihan sudah lunas.'))),
            for (final x in k.belum) ...[
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  isThreeLine: true,
                  title: Text('${x.jenis} · ${x.nominal.rupiah}'),
                  subtitle: Text(
                    '${x.periode}\nJatuh tempo ${formatWaktu(x.jatuhTempo)}\nKode bayar ${x.kodeBayar}',
                  ),
                  trailing: Chip(
                    backgroundColor: x.terlambat ? w.errorContainer : null,
                    label: Text(
                      x.terlambat ? 'Terlambat' : 'Belum lunas',
                      style: TextStyle(color: x.terlambat ? w.onErrorContainer : null),
                    ),
                  ),
                  onTap: () => _bayar(x),
                ),
              ),
              const SizedBox(height: 8),
            ],
            _judul(context, 'Lunas (${k.lunas.length})'),
            if (k.lunas.isEmpty)
              const Card(child: ListTile(title: Text('Belum ada riwayat pembayaran.'))),
            for (final x in k.lunas) ...[
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  isThreeLine: true,
                  leading: Icon(Icons.check_circle, color: w.primary),
                  title: Text('${x.jenis} · ${x.nominal.rupiah}'),
                  subtitle: Text(
                    '${x.periode}\nDibayar ${formatWaktu(x.dibayarPada ?? x.jatuhTempo)}',
                  ),
                  trailing: IconButton(
                    tooltip: 'Cetak kuitansi',
                    icon: const Icon(Icons.receipt_long_outlined),
                    onPressed: () => _kuitansi(k, x),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}