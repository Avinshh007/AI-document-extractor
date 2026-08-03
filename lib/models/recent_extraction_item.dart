import 'document_type_schema.dart';
import 'extraction_response.dart';

class RecentExtractionItem {
  final String id;
  final String timestamp;
  final String fileName;
  final DocumentTypeId documentType;
  final String? detectedType;
  final String imageBase64;
  final ExtractionResponse extractionResult;

  const RecentExtractionItem({
    required this.id,
    required this.timestamp,
    required this.fileName,
    required this.documentType,
    this.detectedType,
    required this.imageBase64,
    required this.extractionResult,
  });

  factory RecentExtractionItem.fromJson(Map<String, dynamic> json) {
    return RecentExtractionItem(
      id: json['id'] as String,
      timestamp: json['timestamp'] as String,
      fileName: json['fileName'] as String,
      documentType: json['documentType'] as String,
      detectedType: json['detectedType'] as String?,
      imageBase64: json['imageBase64'] as String,
      extractionResult: ExtractionResponse.fromJson(
        json['extractionResult'] as Map<String, dynamic>,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp,
      'fileName': fileName,
      'documentType': documentType,
      if (detectedType != null) 'detectedType': detectedType,
      'imageBase64': imageBase64,
      'extractionResult': extractionResult.toJson(),
    };
  }
}
