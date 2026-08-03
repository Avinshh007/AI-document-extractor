import 'field_definition.dart';

typedef DocumentTypeId = String;

class DocumentTypeSchema {
  final DocumentTypeId id;
  final String name;
  final String description;
  final String icon;
  final List<FieldDefinition> fields;
  final String? sampleImage;

  const DocumentTypeSchema({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.fields,
    this.sampleImage,
  });

  factory DocumentTypeSchema.fromJson(Map<String, dynamic> json) {
    return DocumentTypeSchema(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
      fields: (json['fields'] as List<dynamic>?)
              ?.map((e) => FieldDefinition.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      sampleImage: json['sampleImage'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'fields': fields.map((e) => e.toJson()).toList(),
      if (sampleImage != null) 'sampleImage': sampleImage,
    };
  }
}
