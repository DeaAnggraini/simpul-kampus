import 'package:flutter_test/flutter_test.dart';
import 'package:simpul_kampus/akademik.dart';
import 'package:simpul_kampus/keuangan.dart';
import 'package:simpul_kampus/kuitansi_pdf.dart';
import 'package:simpul_kampus/surat.dart';
import 'package:simpul_kampus/surat_pdf.dart';

void main() {
  test('kuitansi PDF terbentuk', () async {
    const t = Tagihan(
      id: 1, nominal: 3500000, jenis: 'UKT', periode: '2026/2027 Ganjil',
      jatuhTempo: '2026-09-01 00:00:00', kodeBayar: 'ABC123456789',
      terlambat: false, dibayarPada: '2026-08-30 10:00:00',
    );
    final b = await buatKuitansi(t: t, nama: 'Mahasiswa Contoh', nim: '4240000001');
    expect(String.fromCharCodes(b.take(4)), '%PDF');
  });

  test('surat aktif PDF terbentuk', () async {
    const p = ProfilLengkap(
      nim: '4240000001', nama: 'Mahasiswa Contoh', email: 'mhs@simpul.test',
      prodi: 'Ilmu Komputer', fakultas: 'Fakultas Sains',
      kurikulum: 'Kurikulum IKOM 2023', angkatan: 2024,
    );
    const s = SuratAktif('001/SA/SIMPUL/2026', 'Beasiswa', '2026-11-21 10:00:00', '2026/2027 Ganjil');
    final b = await buatSuratAktif(s: s, p: p);
    expect(String.fromCharCodes(b.take(4)), '%PDF');
  });
}