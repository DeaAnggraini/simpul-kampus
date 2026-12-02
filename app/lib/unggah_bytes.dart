import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'api_client.dart';
import 'api_config.dart';

/// Unggah berkas dari byte. Jalan di HP, desktop, dan web (tidak butuh path berkas).
extension UnggahBytes on ApiClient {
  Future<void> unggahBytes(
    String jalur,
    String field,
    Uint8List bytes,
    String namaBerkas, {
    Map<String, String> fields = const {},
  }) async {
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/$jalur'))
      ..headers['Accept'] = 'application/json'
      ..fields.addAll(fields)
      ..files.add(http.MultipartFile.fromBytes(field, bytes, filename: namaBerkas));
    if (token != null) req.headers['Authorization'] = 'Bearer $token';

    final http.Response res;
    try {
      res = await http.Response.fromStream(
        await req.send().timeout(const Duration(seconds: 60)),
      );
    } on Exception {
      throw ApiGagal('Server tidak dapat dihubungi. Periksa XAMPP dan alamat API.');
    }

    final Map<String, dynamic> data;
    try {
      data = jsonDecode(res.body) as Map<String, dynamic>;
    } on FormatException {
      throw ApiGagal('Jawaban server bukan JSON. Periksa kode PHP.', status: res.statusCode);
    }
    if (res.statusCode >= 400) {
      if (res.statusCode == 401 && token != null) await saatSesiHabis?.call();
      throw ApiGagal(
        data['pesan'] as String? ?? 'Terjadi kesalahan (${res.statusCode}).',
        status: res.statusCode,
      );
    }
  }
}