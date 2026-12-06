import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';

/// Thin client for the ASP.NET Core backend's two AI endpoints — a direct
/// port of `client/src/services/aiService.ts`. The backend itself
/// (`server/Services/*`) is unchanged; this just calls it over HTTP from a
/// mobile app instead of a browser.
///
/// Set [ApiService.baseUrl] to point at your running `server/` instance, e.g.
/// `http://10.0.2.2:5265` on the Android emulator (which maps to the host
/// machine's `localhost:5265`), or your deployed API's URL.
class ApiService {
  ApiService({String? baseUrl}) : baseUrl = baseUrl ?? ApiService.defaultBaseUrl;

  /// Same default port as `server/Properties/launchSettings.json`
  /// (`http://localhost:5265`). Override via the constructor or
  /// `--dart-define=API_BASE_URL=...` at build time.
  static const defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5265',
  );

  final String baseUrl;

  Uri _uri(String path) => Uri.parse('${baseUrl.replaceAll(RegExp(r"/$"), "")}$path');

  Future<T> _postJson<T>(
    String path,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) decode,
  ) async {
    final response = await http.post(
      _uri(path),
      headers: const {'Content-Type': 'application/json'},
      body: json.encode(body),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      String message = 'Request to $path failed (${response.statusCode})';
      try {
        final payload = json.decode(response.body);
        if (payload is Map && payload['message'] != null) {
          message = payload['message'].toString();
        }
      } catch (_) {
        // Response body wasn't JSON — keep the generic message.
      }
      throw ApiException(message);
    }

    final decoded = json.decode(response.body) as Map<String, dynamic>;
    return decode(decoded);
  }

  // ---- AI Service 1: Question Generator -----------------------------------

  Future<Assessment> generateAssessment({
    required String content,
    required String fileName,
    required String language, // "en" | "ar"
  }) {
    return _postJson(
      '/api/assessments/generate',
      {'content': content, 'fileName': fileName, 'language': language},
      Assessment.fromJson,
    );
  }

  // ---- AI Service 2: Learning Analyzer -------------------------------------

  Future<AnalysisResult> analyzeAssessment({
    required Assessment assessment,
    required List<StudentAnswer> answers,
  }) {
    return _postJson(
      '/api/assessments/analyze',
      {
        'assessment': assessment.toJson(),
        'answers': answers.map((a) => a.toJson()).toList(),
      },
      AnalysisResult.fromJson,
    );
  }
}

class ApiException implements Exception {
  ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}
