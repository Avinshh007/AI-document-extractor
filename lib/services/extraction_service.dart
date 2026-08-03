import '../core/network/api_client.dart';
import '../models/extraction_request.dart';
import '../models/extraction_response.dart';
import '../models/document_type_schema.dart';

class ExtractionService {
  final ApiClient _apiClient;

  ExtractionService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<ExtractionResponse> processDocument({
    required DocumentTypeId documentType,
    required String imageBase64,
    required String mimeType,
  }) async {
    final request = ExtractionRequest(
      documentType: documentType,
      imageBase64: imageBase64,
      mimeType: mimeType,
    );
    return await _apiClient.extractDocument(request);
  }

  Future<bool> checkBackendStatus() async {
    return await _apiClient.checkHealth();
  }
}
