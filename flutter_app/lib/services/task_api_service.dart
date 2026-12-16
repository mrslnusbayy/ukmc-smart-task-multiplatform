import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';

class TaskApiError implements Exception {
  const TaskApiError(this.message);
  final String message;
  static const invalid = TaskApiError('Respons server tidak valid.');
  @override
  String toString() => message;
}

class TaskApiService {
  TaskApiService(
    AppConfig config,
    String code, {
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _endpoint =
           config.tasksUri ??
           (throw const TaskApiError('Alamat API tidak valid.')),
       _code = code,
       _client = client ?? http.Client();

  final Uri _endpoint;
  final http.Client _client;
  final Duration timeout;
  String _code;

  void close() {
    _code = '';
    _client.close();
  }

  Future<Object?> request(
    String method, {
    int? id,
    Map<String, Object>? body,
  }) async {
    if (_code.isEmpty) throw const TaskApiError('Sesi berakhir.');
    try {
      final uri = id == null
          ? _endpoint
          : _endpoint.replace(queryParameters: {'id': '$id'});
      final req = http.Request(method, uri)..followRedirects = false;
      req.headers['Authorization'] = 'Bearer $_code';
      if (body != null) {
        req.headers['Content-Type'] = 'application/json; charset=utf-8';
        req.bodyBytes = utf8.encode(jsonEncode(body));
      }
      final response = await _client
          .send(req)
          .then(http.Response.fromStream)
          .timeout(timeout);
      if (response.statusCode != (method == 'POST' ? 201 : 200)) {
        throw TaskApiError(switch (response.statusCode) {
          400 => 'Permintaan tidak valid.',
          401 => 'Kode akses tidak valid.',
          403 => 'Akses ditolak.',
          404 => 'Tugas tidak ditemukan.',
          405 => 'Metode tidak didukung.',
          422 => 'Periksa kembali data tugas.',
          503 => 'Server sedang dalam pemeliharaan atau belum tersedia.',
          _ => 'Server tidak tersedia. Coba lagi nanti.',
        });
      }
      final envelope = jsonDecode(utf8.decode(response.bodyBytes));
      if (envelope is! Map ||
          envelope['success'] != true ||
          !envelope.containsKey('data')) {
        throw TaskApiError.invalid;
      }
      return envelope['data'];
    } on TaskApiError {
      rethrow;
    } on TimeoutException {
      throw const TaskApiError('Waktu tunggu habis. Periksa koneksi.');
    } on FormatException {
      throw TaskApiError.invalid;
    } catch (_) {
      throw const TaskApiError('Tidak dapat terhubung ke server.');
    }
  }
}
