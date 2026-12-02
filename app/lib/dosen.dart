import 'dart:typed_data';

import 'api_client.dart';

class ProfilDosen {
  const ProfilDosen({
    required this.idDosen,
    required this.nama,
    required this.email,
    required this.adaFoto,
    this.nip,
    this.jabatan,
    this.bidang,
    this.noHp,
    this.alamat,
  });
  final String idDosen, nama, email;
  final String? nip, jabatan, bidang, noHp, alamat;
  final bool adaFoto;

  factory ProfilDosen.dariJson(Map<String, dynamic> j) => ProfilDosen(
    idDosen: j['id_dosen'].toString(),
    nama: j['nama'] as String,
    email: (j['email'] ?? '-') as String,
    nip: j['nip'] as String?,
    jabatan: j['jabatan'] as String?,
    bidang: j['bidang'] as String?,
    noHp: j['no_hp'] as String?,
    alamat: j['alamat'] as String?,
    adaFoto: keInt(j['ada_foto']) == 1,
  );
}

class DosenRepository {
  DosenRepository(this._api);
  final ApiClient _api;

  Future<ProfilDosen> profil() async => ProfilDosen.dariJson(
    (await _api.kirim('GET', 'profil_dosen.php'))['data'] as Map<String, dynamic>,
  );

  Future<void> ubah({
    required String noHp,
    required String alamat,
    required String bidang,
  }) => _api.kirim(
    'POST',
    'profil_dosen.php',
    body: {'no_hp': noHp, 'alamat': alamat, 'bidang': bidang},
  );

  Future<void> unggahFoto(String path) =>
      _api.unggah('foto_dosen.php', 'foto', path);

  /// null bila belum ada foto atau gagal dimuat.
  Future<Uint8List?> foto() async {
    try {
      return Uint8List.fromList(await _api.unduh('foto_dosen.php', {}));
    } on ApiGagal {
      return null;
    }
  }
}