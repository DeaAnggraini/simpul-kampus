import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;

import 'format.dart';
import 'kelas.dart' show formatWaktu;
import 'keuangan.dart';

pw.Widget _baris(String label, String isi) => pw.Padding(
  padding: const pw.EdgeInsets.only(bottom: 6),
  child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
    pw.SizedBox(width: 120, child: pw.Text(label, style: const pw.TextStyle(fontSize: 11))),
    pw.Expanded(child: pw.Text(': $isi', style: const pw.TextStyle(fontSize: 11))),
  ]),
);

// shortcut: nominal ditulis angka saja, belum "terbilang"
Future<Uint8List> buatKuitansi({
  required Tagihan t,
  required String nama,
  required String nim,
}) {
  final doc = pw.Document();
  doc.addPage(
    pw.Page(
      margin: const pw.EdgeInsets.all(40),
      build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Center(
          child: pw.Text('KUITANSI PEMBAYARAN',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        ),
        pw.Center(child: pw.Text('Simpul Kampus', style: const pw.TextStyle(fontSize: 10))),
        pw.SizedBox(height: 20),
        _baris('Nomor', 'KW-${t.id.toString().padLeft(5, '0')}'),
        _baris('Telah diterima dari', '$nama ($nim)'),
        _baris('Untuk pembayaran', '${t.jenis} · ${t.periode}'),
        _baris('Jumlah', t.nominal.rupiah),
        _baris('Kode bayar', t.kodeBayar),
        _baris('Tanggal bayar', formatWaktu(t.dibayarPada ?? t.jatuhTempo)),
        _baris('Status', 'LUNAS'),
        pw.SizedBox(height: 32),
        pw.Text(
          'Dokumen ini dibuat dari aplikasi Simpul Kampus (prototipe). Bukan bukti pembayaran resmi.',
          style: const pw.TextStyle(fontSize: 8),
        ),
      ]),
    ),
  );
  return doc.save();
}