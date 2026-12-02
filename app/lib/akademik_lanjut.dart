import 'api_client.dart';

class MkKurikulum {
  const MkKurikulum({
    required this.kode,
    required this.nama,
    required this.sks,
    required this.status,
    this.nilai,
  });
  final String kode, nama, status; // status: lulus | diambil | mengulang | belum
  final int sks;
  final String? nilai;

  factory MkKurikulum.dariJson(Map<String, dynamic> j) => MkKurikulum(
    kode: j['kode'] as String,
    nama: j['nama'] as String,
    sks: keInt(j['sks']),
    status: j['status'] as String,
    nilai: j['nilai'] as String?,
  );
}

class SemesterKurikulum {
  const SemesterKurikulum(this.ke, this.matakuliah);
  final int ke;
  final List<MkKurikulum> matakuliah;
}

class Kurikulum {
  const Kurikulum(this.nama, this.totalSks, this.sksLulus, this.semester);
  final String nama;
  final int totalSks, sksLulus;
  final List<SemesterKurikulum> semester;

  factory Kurikulum.dariJson(Map<String, dynamic> j) => Kurikulum(
    j['kurikulum'] as String,
    keInt(j['total_sks']),
    keInt(j['sks_lulus']),
    [
      for (final s in j['data'] as List)
        SemesterKurikulum(
          keInt((s as Map<String, dynamic>)['semester_ke']),
          [
            for (final m in s['matakuliah'] as List)
              MkKurikulum.dariJson(m as Map<String, dynamic>),
          ],
        ),
    ],
  );
}

class Kegiatan {
  const Kegiatan(this.judul, this.mulai, this.selesai, this.jenis);
  final String judul, jenis;
  final DateTime mulai;
  final DateTime? selesai;

  factory Kegiatan.dariJson(Map<String, dynamic> j) => Kegiatan(
    j['judul'] as String,
    DateTime.parse(j['mulai'] as String),
    j['selesai'] == null ? null : DateTime.parse(j['selesai'] as String),
    j['jenis'] as String,
  );
}

class AkademikLanjutRepository {
  AkademikLanjutRepository(this._api);
  final ApiClient _api;

  Future<Kurikulum> ambilKurikulum() async =>
      Kurikulum.dariJson(await _api.kirim('GET', 'kurikulum.php'));

  Future<List<Kegiatan>> ambilKalender() async {
    final j = await _api.kirim('GET', 'kalender.php');
    return [
      for (final k in j['data'] as List)
        Kegiatan.dariJson(k as Map<String, dynamic>),
    ];
  }
}