import 'package:flutter_test/flutter_test.dart';
import 'package:simpul_kampus/akademik.dart';
import 'package:simpul_kampus/cetak_pdf.dart';

void main() {
  const p = ProfilLengkap(
    nim: '4240000001', nama: 'Mahasiswa Contoh', email: 'mhs@simpul.test',
    prodi: 'Ilmu Komputer', fakultas: 'Fakultas Sains',
    kurikulum: 'Kurikulum IKOM 2023', angkatan: 2024,
  );
  const s = Semester(
    tahun: '2026/2027', jenis: 'ganjil', sks: 3, sksKumulatif: 3,
    ips: 4.0, ipk: 4.0,
    matakuliah: [NilaiMk(kode: 'IKM303', nama: 'Jaringan Komputer', sks: 3, nilai: 'A')],
  );

  for (final khs in [false, true]) {
    test('PDF ${khs ? 'KHS' : 'KRS'} terbentuk', () async {
      final bytes = await buatPdf(khs: khs, p: p, s: s);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });
  }
}