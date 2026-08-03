import 'package:flutter/foundation.dart';
import '../models/document_type_schema.dart';
import '../models/extraction_response.dart';
import '../models/sample_document.dart';
import '../models/recent_extraction_item.dart';
import '../services/extraction_service.dart';
import '../utils/sample_data.dart';
import 'recent_history_provider.dart';

class ExtractionProvider extends ChangeNotifier {
  final ExtractionService _extractionService;
  
  DocumentTypeId _selectedTypeId = 'marks_memo';
  String? _imageBase64;
  String _mimeType = 'image/png';
  String _fileName = 'document.png';

  bool _isExtracting = false;
  ExtractionResponse? _extractionResult;
  String? _errorMessage;
  bool _isBackendOnline = true;

  // Modals & Drawers state
  bool _isCameraOpen = false;
  bool _isRecentModalOpen = false;
  bool _isZoomOpen = false;

  ExtractionProvider({ExtractionService? extractionService})
      : _extractionService = extractionService ?? ExtractionService() {
    checkBackendHealth();
  }

  DocumentTypeId get selectedTypeId => _selectedTypeId;
  String? get imageBase64 => _imageBase64;
  String get mimeType => _mimeType;
  String get fileName => _fileName;
  bool get isExtracting => _isExtracting;
  ExtractionResponse? get extractionResult => _extractionResult;
  String? get errorMessage => _errorMessage;
  bool get isBackendOnline => _isBackendOnline;

  bool get isCameraOpen => _isCameraOpen;
  bool get isRecentModalOpen => _isRecentModalOpen;
  bool get isZoomOpen => _isZoomOpen;

  DocumentTypeSchema get currentSchema {
    return SampleData.documentSchemas.firstWhere(
      (s) => s.id == _selectedTypeId,
      orElse: () => SampleData.documentSchemas.first,
    );
  }

  void setSelectedTypeId(DocumentTypeId id) {
    _selectedTypeId = id;
    if (_extractionResult != null) {
      _extractionResult = null;
    }
    notifyListeners();
  }

  void setImageData({
    required String base64Data,
    required String mimeType,
    required String fileName,
  }) {
    _imageBase64 = base64Data;
    _mimeType = mimeType;
    _fileName = fileName;
    _extractionResult = null;
    _errorMessage = null;
    notifyListeners();
  }

  void selectSampleDocument(SampleDocument sample) {
    _selectedTypeId = sample.documentType;
    _imageBase64 = sample.base64Data;
    _mimeType = sample.mimeType;
    _fileName = '${sample.title.toLowerCase().replaceAll(RegExp(r'\s+'), '_')}.png';
    _extractionResult = null;
    _errorMessage = null;
    notifyListeners();
  }

  void selectRecentItem(RecentExtractionItem item) {
    _selectedTypeId = item.documentType;
    _imageBase64 = item.imageBase64;
    _fileName = item.fileName;
    _extractionResult = item.extractionResult;
    _errorMessage = null;
    notifyListeners();
  }

  void clearImage() {
    _imageBase64 = null;
    _extractionResult = null;
    _errorMessage = null;
    notifyListeners();
  }

  void dismissError() {
    _errorMessage = null;
    notifyListeners();
  }

  void setCameraOpen(bool open) {
    _isCameraOpen = open;
    notifyListeners();
  }

  void setRecentModalOpen(bool open) {
    _isRecentModalOpen = open;
    notifyListeners();
  }

  void setZoomOpen(bool open) {
    _isZoomOpen = open;
    notifyListeners();
  }

  Future<void> checkBackendHealth() async {
    _isBackendOnline = await _extractionService.checkBackendStatus();
    notifyListeners();
  }

  Future<void> runExtraction(RecentHistoryProvider historyProvider) async {
    if (_imageBase64 == null) {
      _errorMessage = 'Please upload or capture a document image first.';
      notifyListeners();
      return;
    }

    _isExtracting = true;
    _errorMessage = null;
    _extractionResult = null;
    notifyListeners();

    final result = await _extractionService.processDocument(
      documentType: _selectedTypeId,
      imageBase64: _imageBase64!,
      mimeType: _mimeType,
    );

    _isExtracting = false;

    if (!result.success) {
      _errorMessage = result.error ?? 'Failed to extract document details.';
    } else {
      _extractionResult = result;

      // Save to recent history (up to 5 items)
      final newItem = RecentExtractionItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp: DateTime.now().toIso8601String(),
        fileName: _fileName,
        documentType: _selectedTypeId,
        detectedType: result.detectedDocumentType ?? currentSchema.name,
        imageBase64: _imageBase64!,
        extractionResult: result,
      );

      await historyProvider.addItem(newItem);
    }

    notifyListeners();
  }

  void updateExtractedDataField(String key, dynamic value) {
    if (_extractionResult != null) {
      final updatedData = Map<String, dynamic>.from(_extractionResult!.data);
      if (value == null || value.toString().trim().isEmpty) {
        updatedData[key] = null;
      } else {
        updatedData[key] = value;
      }
      _extractionResult = _extractionResult!.copyWith(data: updatedData);
      notifyListeners();
    }
  }
}
