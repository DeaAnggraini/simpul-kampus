import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';

class ApiGagal implements Exception {
  ApiGagal(this.pesan, {this.status});
  final String pesan;
  final int? status;
  @override
  String toString() => pesan;
}

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  String? token;

  /// Dipanggil bila server menjawab 401 saat sudah login (sesi habis).
  Future<void> Function()? saatSesiHabis;

  Future<Map<String, dynamic>> kirim(
    String metode,
    String jalur, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) {
    final uri = Uri.parse('$baseUrl/$jalur').replace(queryParameters: query);
    final req = http.Request(metode, uri)
      ..headers['Content-Type'] = 'application/json';
    if (body != null) req.body = jsonEncode(body);
    return _jalankan(req, jalur, const Duration(seconds: 10));
  }

  /// Unggah satu berkas (multipart). Field PHP: $_FILES[field], teks tambahan: $_POST.
  Future<Map<String, dynamic>> unggah(
    String jalur,
    String field,
    String pathBerkas, {
    Map<String, String> fields = const {},
  }) async {
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/$jalur'))
      ..fields.addAll(fields)
      ..files.add(await http.MultipartFile.fromPath(field, pathBerkas));
    return _jalankan(req, jalur, const Duration(seconds: 30));
  }

  /// Unduh berkas mentah dengan token.
  Future<List<int>> unduh(String jalur, Map<String, String> query) async {
    final req = http.Request(
      'GET',
      Uri.parse('$baseUrl/$jalur').replace(queryParameters: query),
    );
    if (token != null) req.headers['Authorization'] = 'Bearer $token';
    try {
      final res = await http.Response.fromStream(
        await _client.send(req).timeout(const Duration(seconds: 60)),
      );
      if (res.statusCode >= 400) {
        String? pesan;
        try {
          pesan = (jsonDecode(res.body) as Map<String, dynamic>)['pesan'] as String?;
        } on Exception {
          pesan = null;
        }
        throw ApiGagal(pesan ?? 'Berkas tidak dapat diunduh.', status: res.statusCode);
      }
      return res.bodyBytes;
    } on ApiGagal {
      rethrow;
    } on Exception {
      throw ApiGagal('Berkas tidak dapat diunduh. Periksa koneksi internet Anda.');
    }
  }

  Future<Map<String, dynamic>> _jalankan(
    http.BaseRequest req,
    String jalur,
    Duration batas,
  ) async {
    req.headers['Accept'] = 'application/json';
    if (token != null) req.headers['Authorization'] = 'Bearer $token';

    final http.Response res;
    try {
      final stream = await _client.send(req).timeout(batas);
      res = await http.Response.fromStream(stream);
    } on Exception {
      throw ApiGagal(
        'Server tidak dapat dihubungi. Periksa koneksi internet Anda lalu coba lagi.',
      );
    }

    final Map<String, dynamic> data;
    try {
      data = res.body.isEmpty
          ? {}
          : jsonDecode(res.body) as Map<String, dynamic>;
    } on FormatException {
      throw ApiGagal(
        'Terjadi gangguan pada server. Coba lagi beberapa saat.',
        status: res.statusCode,
      );
    }

    if (res.statusCode >= 400) {
      if (res.statusCode == 401 && token != null && jalur != 'keluar.php') {
        await saatSesiHabis?.call();
      }
      throw ApiGagal(
        data['pesan'] as String? ?? 'Terjadi kesalahan (${res.statusCode}).',
        status: res.statusCode,
      );
    }
    return data;
  }
}

/// MySQL kadang mengirim angka sebagai teks. Terima keduanya.
int keInt(Object? nilai) => nilai is int ? nilai : int.parse('$nilai');