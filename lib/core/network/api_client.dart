import 'dart:async' as async;
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../error/exceptions.dart';
import 'api_config.dart';

/// Client HTTP generic, reutilizabil pentru orice endpoint.
/// Face cererea, verifică codul de status și decodează JSON-ul.
class ApiClient {
  ApiClient({
    http.Client? client,
    this.baseUrl = ApiConfig.baseUrl,
    this.timeout = ApiConfig.timeout,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;
  final Duration timeout;

  /// GET [path] și returnează corpul răspunsului decodat ca obiect JSON.
  Future<Map<String, dynamic>> getJson(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(timeout);
    } on async.TimeoutException {
      throw const TimeoutException();
    } on http.ClientException {
      // http 1.x împachetează aici și SocketException (fără internet).
      throw const NetworkException();
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ServerException(response.statusCode);
    }

    try {
      // utf8.decode ca să nu se strice diacriticele / caracterele speciale.
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) throw const ParsingException();
      return decoded;
    } on FormatException {
      throw const ParsingException();
    }
  }

  void close() => _client.close();
}
