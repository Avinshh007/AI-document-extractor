import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_strings.dart';
import '../models/recent_extraction_item.dart';

class LocalStorageService {
  Future<List<RecentExtractionItem>> getRecentHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(AppStrings.storageHistoryKey);
      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> list = jsonDecode(jsonString);
        return list
            .map((e) => RecentExtractionItem.fromJson(e as Map<String, dynamic>))
            .take(5)
            .toList();
      }
    } catch (e) {
      // Return empty list on parse/storage error
    }
    return [];
  }

  Future<void> saveRecentHistory(List<RecentExtractionItem> history) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final takeFive = history.take(5).toList();
      final jsonString = jsonEncode(takeFive.map((e) => e.toJson()).toList());
      await prefs.setString(AppStrings.storageHistoryKey, jsonString);
    } catch (e) {
      // Handle storage exception
    }
  }

  Future<void> clearRecentHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppStrings.storageHistoryKey);
    } catch (e) {
      // Handle storage exception
    }
  }
}
