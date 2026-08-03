import 'document_type_schema.dart';

class ExtractionRequest {
  final DocumentTypeId documentType;
  final String imageBase64;
  final String mimeType;

  const ExtractionRequest({
    required this.documentType,
    required this.imageBase64,
    required this.mimeType,
  });

  Map<String, dynamic> toJson() {
    return {
      'documentType': documentType,
      'imageBase64': imageBase64,
      'mimeType': mimeType,
    };
  }
}
