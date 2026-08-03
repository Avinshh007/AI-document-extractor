import 'package:flutter/foundation.dart';
import '../models/recent_extraction_item.dart';
import '../services/local_storage_service.dart';

class RecentHistoryProvider extends ChangeNotifier {
  final LocalStorageService _storageService;
  List<RecentExtractionItem> _history = [];
  bool _isLoading = false;

  RecentHistoryProvider({LocalStorageService? storageService})
      : _storageService = storageService ?? LocalStorageService() {
    loadHistory();
  }

  List<RecentExtractionItem> get history => _history;
  int get count => _history.length;
  bool get isLoading => _isLoading;

  Future<void> loadHistory() async {
    _isLoading = true;
    notifyListeners();
    _history = await _storageService.getRecentHistory();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addItem(RecentExtractionItem item) async {
    _history.removeWhere((existing) => existing.id == item.id);
    _history.insert(0, item);
    if (_history.length > 5) {
      _history = _history.sublist(0, 5);
    }
    notifyListeners();
    await _storageService.saveRecentHistory(_history);
  }

  Future<void> clearHistory() async {
    _history.clear();
    notifyListeners();
    await _storageService.clearRecentHistory();
  }
}
