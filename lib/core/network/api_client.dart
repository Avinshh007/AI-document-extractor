import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/app_strings.dart';
import '../../models/extraction_request.dart';
import '../../models/extraction_response.dart';

class ApiClient {
  final http.Client _client;
  final String baseUrl;

  ApiClient({http.Client? client, String? customBaseUrl})
      : _client = client ?? http.Client(),
        baseUrl = customBaseUrl ?? AppStrings.apiBaseUrl;

  Future<ExtractionResponse> extractDocument(ExtractionRequest request) async {
    final url = Uri.parse('$baseUrl${AppStrings.extractEndpoint}');
    try {
      final response = await _client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(request.toJson()),
      ).timeout(const Duration(seconds: 45));

      final jsonMap = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode != 200) {
        return ExtractionResponse(
          success: false,
          documentType: request.documentType,
          data: {},
          error: jsonMap['error']?.toString() ??
              'Server returned error code ${response.statusCode}',
        );
      }

      return ExtractionResponse.fromJson(jsonMap);
    } catch (e) {
      return ExtractionResponse(
        success: false,
        documentType: request.documentType,
        data: {},
        error: e.toString().contains('TimeoutException')
            ? 'Extraction request timed out. Please check server connection.'
            : 'Failed to connect to backend extraction service (${e.toString()})',
      );
    }
  }

  Future<bool> checkHealth() async {
    final url = Uri.parse('$baseUrl${AppStrings.healthEndpoint}');
    try {
      final response = await _client.get(url).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        return body['status'] == 'ok';
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
