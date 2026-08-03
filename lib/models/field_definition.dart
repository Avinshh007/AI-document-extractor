class FieldDefinition {
  final String key;
  final String label;
  final String? description;
  final String? type;

  const FieldDefinition({
    required this.key,
    required this.label,
    this.description,
    this.type,
  });

  factory FieldDefinition.fromJson(Map<String, dynamic> json) {
    return FieldDefinition(
      key: json['key'] as String,
      label: json['label'] as String,
      description: json['description'] as String?,
      type: json['type'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key': key,
      'label': label,
      if (description != null) 'description': description,
      if (type != null) 'type': type,
    };
  }
}
