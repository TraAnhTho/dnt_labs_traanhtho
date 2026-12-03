import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class WeatherFailure implements Exception {
  const WeatherFailure(this.message);

  final String message;
}

class NetworkHelper {
  NetworkHelper({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<Map<String, dynamic>> getJson(Uri uri) async {
    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw const WeatherFailure(
          'Máy chủ thời tiết chưa phản hồi đúng. Hãy thử lại.',
        );
      }
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! Map<String, dynamic>) {
        throw const FormatException();
      }
      return data;
    } on TimeoutException {
      throw const WeatherFailure('Kết nối quá chậm. Hãy thử lại.');
    } on http.ClientException {
      throw const WeatherFailure('Không kết nối được. Hãy kiểm tra Internet.');
    } on FormatException {
      throw const WeatherFailure(
        'Dữ liệu thời tiết không đọc được. Hãy thử lại.',
      );
    }
  }

  void close() => _client.close();
}
