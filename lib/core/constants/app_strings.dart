import 'package:flutter/foundation.dart';

class AppStrings {
  static const String appTitle = 'DocExtract AI';
  static const String appSubtitle = 'Intelligent Document Extractor';
  static const String appVersion = '1.0.4-stable';
  static const String copyright = '© DocExtract Systems';
  static const String modelName = 'Gemini 3.6 Flash';
  static const String parserName = 'Structured Parser';

  // Configurable REST API Base URLs
  static String get apiBaseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000';
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    } else {
      return 'http://localhost:3000';
    }
  }

  static const String extractEndpoint = '/api/extract';
  static const String healthEndpoint = '/api/health';
  static const String docTypesEndpoint = '/api/document-types';

  static const String storageHistoryKey = 'doc_extract_recent_history';
}
