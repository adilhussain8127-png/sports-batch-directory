import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/batch.dart';

/// An error with a message that is safe to show to the user.
class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

/// All calls to the Node.js API live here, so screens never deal with URLs or JSON.
class BatchService {
  final http.Client _client;

  BatchService({http.Client? client}) : _client = client ?? http.Client();

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('${ApiConfig.baseUrl}$path').replace(queryParameters: query);

  static const _jsonHeaders = {'Content-Type': 'application/json'};

  /// GET /api/batches  (or /api/batches?sport=Cricket)
  Future<List<Batch>> fetchBatches({String? sport}) async {
    final query = (sport == null || sport == 'All') ? null : {'sport': sport};
    final response = await _send(() => _client.get(_uri(ApiConfig.batchesPath, query)));
    final body = _decode(response);
    final list = body['data'] as List;
    return list.map((item) => Batch.fromJson(item as Map<String, dynamic>)).toList();
  }

  /// POST /api/batches
  Future<Batch> createBatch(Batch batch) async {
    final response = await _send(() => _client.post(
          _uri(ApiConfig.batchesPath),
          headers: _jsonHeaders,
          body: jsonEncode(batch.toCreateJson()),
        ));
    return Batch.fromJson(_decode(response)['data'] as Map<String, dynamic>);
  }

  /// PATCH /api/batches/:id/book
  Future<Batch> bookSeat(String id) async {
    final response = await _send(
      () => _client.patch(_uri('${ApiConfig.batchesPath}/$id/book'), headers: _jsonHeaders),
    );
    return Batch.fromJson(_decode(response)['data'] as Map<String, dynamic>);
  }

  /// Runs a request and turns network problems into friendly messages.
  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const ApiException('The server took too long to respond. Please try again.');
    } on SocketException {
      throw const ApiException('Cannot reach the server. Check that the backend is running.');
    } on http.ClientException {
      throw const ApiException('Cannot reach the server. Check that the backend is running.');
    }
  }

  /// Reads the JSON body. For 4xx/5xx responses, throws the server's own message
  /// (e.g. "Batch is full").
  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException('Unexpected response from server (${response.statusCode})');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }
    throw ApiException(body['message'] as String? ?? 'Request failed (${response.statusCode})');
  }
}
