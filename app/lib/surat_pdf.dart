import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;

import 'akademik.dart';
import 'surat.dart';

pw.Widget _baris(String label, String isi) => pw.Padding(
  padding: const pw.EdgeInsets.only(bottom: 4),
  child: pw.Row(children: [
    pw.SizedBox(width: 100, child: pw.Text(label, style: const pw.TextStyle(fontSize: 11))),
    pw.Text(': $isi', style: const pw.TextStyle(fontSize: 11)),
  ]),
);

Future<Uint8List> buatSuratAktif({required SuratAktif s, required ProfilLengkap p}) {
  const gaya = pw.TextStyle(fontSize: 11, lineSpacing: 4);
  final doc = pw.Document();
  doc.addPage(
    pw.Page(
      margin: const pw.EdgeInsets.all(48),
      build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Center(
          child: pw.Text('SURAT KETERANGAN AKTIF KULIAH',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        ),
        pw.Center(child: pw.Text('Nomor: ${s.nomor}', style: const pw.TextStyle(fontSize: 11))),
        pw.SizedBox(height: 24),
        pw.Text('Yang bertanda tangan di bawah ini menerangkan bahwa:', style: gaya),
        pw.SizedBox(height: 8),
        _baris('Nama', p.nama),
        _baris('NIM', p.nim),
        _baris('Program studi', p.prodi),
        _baris('Fakultas', p.fakultas),
        _baris('Angkatan', '${p.angkatan}'),
        pw.SizedBox(height: 8),
        pw.Text('adalah benar mahasiswa aktif pada semester ${s.periode}.', style: gaya),
        pw.SizedBox(height: 8),
        pw.Text('Surat ini dibuat untuk keperluan: ${s.keperluan}.', style: gaya),
        pw.SizedBox(height: 8),
        pw.Text('Demikian surat keterangan ini dibuat untuk dipergunakan sebagaimana mestinya.', style: gaya),
        pw.SizedBox(height: 32),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Column(children: [
            pw.Text(s.dibuat.length >= 10 ? s.dibuat.substring(0, 10) : s.dibuat,
                style: const pw.TextStyle(fontSize: 11)),
            pw.Text('Bagian Akademik', style: const pw.TextStyle(fontSize: 11)),
            pw.SizedBox(height: 48),
            pw.Text('(.....................)', style: const pw.TextStyle(fontSize: 11)),
          ]),
        ),
        pw.Spacer(),
        pw.Text(
          'Dokumen ini dibuat dari aplikasi Simpul Kampus (prototipe). Bukan surat resmi.',
          style: const pw.TextStyle(fontSize: 8),
        ),
      ]),
    ),
  );
  return doc.save();
}