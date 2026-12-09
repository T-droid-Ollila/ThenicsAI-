import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';

class ApiClient {
  /// The access token is managed by Supabase Auth; never accept a user ID from UI input.
  Future<dynamic> request(String path, {String method = 'GET', Object? body}) async {
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    final uri = Uri.parse('${AppConfig.apiUrl}$path');
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token != null) headers['Authorization'] = 'Bearer $token';
    late http.Response response;
    try {
      if (method == 'POST') {
        response = await http.post(uri, headers: headers, body: jsonEncode(body ?? {})).timeout(const Duration(seconds: 15));
      } else if (method == 'PUT') {
        response = await http.put(uri, headers: headers, body: jsonEncode(body ?? {})).timeout(const Duration(seconds: 15));
      } else if (method == 'DELETE') {
        response = await http.delete(uri, headers: headers).timeout(const Duration(seconds: 15));
      } else {
        response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 15));
      }
    } catch (_) {
      throw Exception('Could not reach the ThenicsAI API. Check the hosting URL and connection.');
    }
    dynamic data;
    try { data = jsonDecode(response.body); } catch (_) { data = {}; }
    if (response.statusCode >= 400) {
      final message = data is Map && data['detail'] != null ? data['detail'] : 'Request failed (${response.statusCode})';
      throw Exception('$message');
    }
    return data;
  }
}
