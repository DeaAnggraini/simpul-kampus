import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'api_client.dart';
import 'format.dart';
import 'keuangan.dart';

/// Mengembalikan true bila pembayaran simulasi dicatat.
Future<bool?> bukaCaraBayar(
  BuildContext context,
  Tagihan t,
  KeuanganRepository repo,
) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _CaraBayar(t: t, repo: repo),
);

class _CaraBayar extends StatefulWidget {
  const _CaraBayar({required this.t, required this.repo});
  final Tagihan t;
  final KeuanganRepository repo;
  @override
  State<_CaraBayar> createState() => _CaraBayarState();
}

class _CaraBayarState extends State<_CaraBayar> {
  bool _sibuk = false;
  String? _galat;

  Future<void> _bayar() async {
    setState(() {
      _sibuk = true;
      _galat = null;
    });
    try {
      await widget.repo.bayar(widget.t.id);
      if (mounted) Navigator.pop(context, true);
    } on ApiGagal catch (e) {
      if (mounted) setState(() => _galat = e.pesan);
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  Widget _langkah(List<String> isi) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < isi.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 24, child: Text('${i + 1}.')),
            Expanded(child: Text(isi[i])),
          ]),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final tema = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Cara bayar', style: tema.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text('${t.jenis} · ${t.nominal.rupiah}'),
            Text('Kode bayar ${t.kodeBayar}'),
            const SizedBox(height: 16),
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                color: Colors.white, // QR harus latar putih agar terbaca di mode gelap
                child: QrImageView(
                  data: 'SIMULASI|${t.kodeBayar}|${t.nominal}',
                  size: 180,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'QR contoh untuk simulasi, bukan QRIS asli dan tidak dapat dibayar.',
              textAlign: TextAlign.center,
              style: tema.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            ExpansionTile(
              initiallyExpanded: true,
              title: const Text('Lewat QRIS'),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _langkah([
                  'Buka aplikasi dompet digital atau mobile banking.',
                  'Pilih menu Bayar atau Scan QR.',
                  'Pindai kode QR, lalu periksa nama dan nominal.',
                  'Konfirmasi dengan PIN Anda.',
                  'Simpan bukti pembayaran. Status tagihan menjadi lunas setelah diverifikasi.',
                ]),
              ],
            ),
            ExpansionTile(
              title: const Text('Lewat transfer bank'),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _langkah([
                  'Pilih menu Transfer atau Virtual Account di aplikasi bank.',
                  'Masukkan kode bayar ${t.kodeBayar} sebagai nomor tujuan.',
                  'Pastikan nominal tepat ${t.nominal.rupiah}.',
                  'Konfirmasi, lalu simpan bukti transfer.',
                ]),
              ],
            ),
            if (_galat != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_galat!, style: TextStyle(color: tema.colorScheme.error)),
              ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _sibuk ? null : _bayar,
              icon: const Icon(Icons.check_circle_outline),
              label: Text(_sibuk ? 'Memproses...' : 'Simulasikan pembayaran'),
            ),
          ],
        ),
      ),
    );
  }
}