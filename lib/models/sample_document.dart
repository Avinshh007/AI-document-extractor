import 'document_type_schema.dart';

class SampleDocument {
  final String id;
  final String title;
  final DocumentTypeId documentType;
  final String thumbnail;
  final String mimeType;
  final String base64Data;

  const SampleDocument({
    required this.id,
    required this.title,
    required this.documentType,
    required this.thumbnail,
    required this.mimeType,
    required this.base64Data,
  });

  factory SampleDocument.fromJson(Map<String, dynamic> json) {
    return SampleDocument(
      id: json['id'] as String,
      title: json['title'] as String,
      documentType: json['documentType'] as String,
      thumbnail: json['thumbnail'] as String,
      mimeType: json['mimeType'] as String,
      base64Data: json['base64Data'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'documentType': documentType,
      'thumbnail': thumbnail,
      'mimeType': mimeType,
      'base64Data': base64Data,
    };
  }
}
