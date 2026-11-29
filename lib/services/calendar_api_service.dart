import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class CalendarApiException implements Exception {
  final String message;
  final String? code;

  const CalendarApiException(this.message, {this.code});

  bool get requiresReauthentication => code == 'CALENDAR_REAUTH_REQUIRED';

  @override
  String toString() => message;
}

class CalendarApiService {
  static const String _host =
      kReleaseMode ? 'https://movieit.dcism.org' : 'http://localhost:3000';
  static const String _baseUrl = '$_host/api/calendar';

  final http.Client _httpClient;
  final SupabaseClient _supabaseClient;

  CalendarApiService({http.Client? httpClient, SupabaseClient? supabaseClient})
      : _httpClient = httpClient ?? http.Client(),
        _supabaseClient = supabaseClient ?? Supabase.instance.client;

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final token = _supabaseClient.auth.currentSession?.accessToken;
    if (token == null) {
      throw const CalendarApiException('Sign in to use Google Calendar.');
    }

    final uri = Uri.parse('$_baseUrl$path');
    final headers = <String, String>{
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
    };

    final response = switch (method) {
      'GET' => await _httpClient.get(uri, headers: headers),
      'POST' => await _httpClient.post(uri,
          headers: headers, body: jsonEncode(body)),
      'DELETE' => await _httpClient.delete(uri, headers: headers),
      _ => throw ArgumentError.value(method, 'method', 'Unsupported method'),
    };

    Map<String, dynamic> payload = const {};
    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) payload = decoded;
      } on FormatException {
        // Preserve a useful status based error for non-JSON server responses.
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CalendarApiException(
        payload['message'] as String? ??
            'Calendar request failed (${response.statusCode}).',
        code: payload['code'] as String?,
      );
    }
    return payload;
  }

  Future<bool> isConnected() async {
    final response = await _request('GET', '/status');
    return response['connected'] == true;
  }

  Future<String> getAuthUrl() async {
    final response = await _request('GET', '/auth-url');
    final url = response['url'];
    if (url is! String || url.isEmpty) {
      throw const CalendarApiException(
          'The server did not return a Google authorization URL.');
    }
    return url;
  }

  Future<void> disconnect() async {
    await _request('DELETE', '/disconnect');
  }

  Future<String> createEvent(String nightId) async {
    final response = await _request('POST', '/events',
        body: {'nightId': nightId});
    final eventId = response['googleEventId'];
    if (eventId is! String || eventId.isEmpty) {
      throw const CalendarApiException(
          'The server did not return the Google Calendar event ID.');
    }
    return eventId;
  }

  Future<void> deleteEvent(String nightId) async {
    await _request('DELETE', '/events/${Uri.encodeComponent(nightId)}');
  }
}
