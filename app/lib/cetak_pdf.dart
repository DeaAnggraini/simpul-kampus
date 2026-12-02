import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'akademik.dart';

const _bobot = {'A': 4, 'B': 3, 'C': 2, 'D': 1, 'E': 0};

pw.Widget _sel(String t, {bool tebal = false, bool tengah = false}) => pw.Padding(
  padding: const pw.EdgeInsets.all(4),
  child: pw.Text(
    t,
    textAlign: tengah ? pw.TextAlign.center : pw.TextAlign.left,
    style: pw.TextStyle(
      fontSize: 10,
      fontWeight: tebal ? pw.FontWeight.bold : pw.FontWeight.normal,
    ),
  ),
);

pw.Widget _id(String label, String isi) => pw.Padding(
  padding: const pw.EdgeInsets.only(bottom: 2),
  child: pw.Row(children: [
    pw.SizedBox(width: 110, child: pw.Text(label, style: const pw.TextStyle(fontSize: 10))),
    pw.Text(': $isi', style: const pw.TextStyle(fontSize: 10)),
  ]),
);

/// [khs] true = KHS (ada nilai), false = KRS.
Future<Uint8List> buatPdf({
  required bool khs,
  required ProfilLengkap p,
  required Semester s,
}) {
  final totalSks = s.matakuliah.fold<int>(0, (a, m) => a + m.sks);
  final kepala = ['No', 'Kode', 'Mata kuliah', 'SKS', if (khs) ...['Nilai', 'Mutu']];
  final Map<int, pw.TableColumnWidth> lebar = {
    0: const pw.FixedColumnWidth(28),
    1: const pw.FixedColumnWidth(62),
    2: const pw.FlexColumnWidth(),
    3: const pw.FixedColumnWidth(34),
    if (khs) 4: const pw.FixedColumnWidth(40),
    if (khs) 5: const pw.FixedColumnWidth(40),
  };
  final d = DateTime.now();

  final doc = pw.Document();
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (_) => [
        pw.Center(
          child: pw.Text(
            khs ? 'KARTU HASIL STUDI (KHS)' : 'KARTU RENCANA STUDI (KRS)',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Center(child: pw.Text('Simpul Kampus', style: const pw.TextStyle(fontSize: 10))),
        pw.SizedBox(height: 16),
        _id('NIM', p.nim),
        _id('Nama', p.nama),
        _id('Program studi', p.prodi),
        _id('Fakultas', p.fakultas),
        _id('Semester', s.judul),
        if (!khs) _id('Dosen PA', p.dosenPa ?? '-'),
        pw.SizedBox(height: 12),
        pw.Table(
          border: pw.TableBorder.all(width: 0.5),
          columnWidths: lebar,
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey300),
              children: [for (final k in kepala) _sel(k, tebal: true)],
            ),
            for (var i = 0; i < s.matakuliah.length; i++)
              pw.TableRow(children: [
                _sel('${i + 1}', tengah: true),
                _sel(s.matakuliah[i].kode),
                _sel(s.matakuliah[i].nama),
                _sel('${s.matakuliah[i].sks}', tengah: true),
                if (khs) ...[
                  _sel(s.matakuliah[i].nilai ?? '-', tengah: true),
                  _sel(
                    s.matakuliah[i].nilai == null
                        ? '-'
                        : '${s.matakuliah[i].sks * (_bobot[s.matakuliah[i].nilai!.toUpperCase()] ?? 0)}',
                    tengah: true,
                  ),
                ],
              ]),
          ],
        ),
        pw.SizedBox(height: 12),
        if (khs) ...[
          _id('SKS bernilai', '${s.sks}'),
          _id('IPS', s.ips?.toStringAsFixed(2) ?? '-'),
          _id('IPK', s.ipk?.toStringAsFixed(2) ?? '-'),
          _id('SKS kumulatif', '${s.sksKumulatif}'),
        ] else
          _id('Total SKS', '$totalSks'),
        pw.SizedBox(height: 32),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(children: [
              pw.Text(khs ? '' : 'Dosen PA', style: const pw.TextStyle(fontSize: 10)),
              pw.SizedBox(height: 48),
              pw.Text(khs ? '' : (p.dosenPa ?? '(.....................)'),
                  style: const pw.TextStyle(fontSize: 10)),
            ]),
            pw.Column(children: [
              pw.Text('Mahasiswa', style: const pw.TextStyle(fontSize: 10)),
              pw.SizedBox(height: 48),
              pw.Text(p.nama, style: const pw.TextStyle(fontSize: 10)),
            ]),
          ],
        ),
        pw.SizedBox(height: 24),
        pw.Text(
          'Dicetak ${d.day}-${d.month}-${d.year} dari aplikasi Simpul Kampus (prototipe). Bukan dokumen resmi.',
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
        ),
      ],
    ),
  );
  return doc.save();
}