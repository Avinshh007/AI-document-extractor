import 'document_type_schema.dart';

class ExtractionResponse {
  final bool success;
  final DocumentTypeId documentType;
  final String? detectedDocumentType;
  final Map<String, dynamic> data;
  final String? rawResponseText;
  final String? error;
  final int? processingTimeMs;

  const ExtractionResponse({
    required this.success,
    required this.documentType,
    this.detectedDocumentType,
    required this.data,
    this.rawResponseText,
    this.error,
    this.processingTimeMs,
  });

  factory ExtractionResponse.fromJson(Map<String, dynamic> json) {
    return ExtractionResponse(
      success: json['success'] as bool? ?? false,
      documentType: json['documentType'] as String? ?? 'auto_detect',
      detectedDocumentType: json['detectedDocumentType'] as String?,
      data: (json['data'] as Map<String, dynamic>?) ?? {},
      rawResponseText: json['rawResponseText'] as String?,
      error: json['error'] as String?,
      processingTimeMs: json['processingTimeMs'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'documentType': documentType,
      if (detectedDocumentType != null) 'detectedDocumentType': detectedDocumentType,
      'data': data,
      if (rawResponseText != null) 'rawResponseText': rawResponseText,
      if (error != null) 'error': error,
      if (processingTimeMs != null) 'processingTimeMs': processingTimeMs,
    };
  }

  ExtractionResponse copyWith({
    bool? success,
    DocumentTypeId? documentType,
    String? detectedDocumentType,
    Map<String, dynamic>? data,
    String? rawResponseText,
    String? error,
    int? processingTimeMs,
  }) {
    return ExtractionResponse(
      success: success ?? this.success,
      documentType: documentType ?? this.documentType,
      detectedDocumentType: detectedDocumentType ?? this.detectedDocumentType,
      data: data ?? this.data,
      rawResponseText: rawResponseText ?? this.rawResponseText,
      error: error ?? this.error,
      processingTimeMs: processingTimeMs ?? this.processingTimeMs,
    );
  }
}
