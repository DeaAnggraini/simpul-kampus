import 'api_client.dart';

class SuratAktif {
  const SuratAktif(this.nomor, this.keperluan, this.dibuat, this.periode);
  final String nomor, keperluan, dibuat, periode;
}

class DataSurat {
  const DataSurat(this.aktif, this.daftar);
  final bool aktif;
  final List<SuratAktif> daftar;
}

class SuratRepository {
  SuratRepository(this._api);
  final ApiClient _api;

  Future<DataSurat> ambil() async {
    final j = await _api.kirim('GET', 'surat.php');
    return DataSurat(j['aktif'] == true, [
      for (final s in j['data'] as List)
        SuratAktif(
          (s as Map<String, dynamic>)['nomor'] as String? ?? '-',
          s['keperluan'] as String,
          s['dibuat'] as String,
          s['periode'] as String,
        ),
    ]);
  }

  Future<void> ajukan(String keperluan) =>
      _api.kirim('POST', 'surat.php', body: {'keperluan': keperluan});
}