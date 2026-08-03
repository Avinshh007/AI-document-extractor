import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/constants/app_colors.dart';
import '../providers/extraction_provider.dart';
import '../providers/recent_history_provider.dart';

class RecentExtractionsModal extends StatelessWidget {
  const RecentExtractionsModal({super.key});

  @override
  Widget build(BuildContext context) {
    final extractionProvider = context.watch<ExtractionProvider>();
    final historyProvider = context.watch<RecentHistoryProvider>();

    if (!extractionProvider.isRecentModalOpen) return const SizedBox.shrink();

    return Material(
      color: Colors.black.withOpacity(0.5),
      child: Stack(
        children: [
          GestureDetector(
            onTap: () => extractionProvider.setRecentModalOpen(false),
            child: Container(color: Colors.transparent),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: 380,
              height: double.infinity,
              color: Colors.white,
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: AppColors.slate50,
                      border: Border(bottom: BorderSide(color: AppColors.slate200)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.indigo100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(LucideIcons.history,
                                  color: AppColors.indigo700, size: 20),
                            ),
                            const SizedBox(width: 10),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Recent Extractions',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.slate900,
                                  ),
                                ),
                                Text(
                                  'History stored in local cache',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.slate500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(LucideIcons.x, color: AppColors.slate400),
                          onPressed: () => extractionProvider.setRecentModalOpen(false),
                        ),
                      ],
                    ),
                  ),

                  // History Items List
                  Expanded(
                    child: historyProvider.history.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(32.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(LucideIcons.fileText,
                                      size: 40, color: AppColors.slate300),
                                  SizedBox(height: 12),
                                  Text('No Recent Extractions',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.slate700)),
                                  SizedBox(height: 4),
                                  Text(
                                    'Upload a marks memo or document to see recent history.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontSize: 12, color: AppColors.slate500),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: historyProvider.history.length,
                            itemBuilder: (context, index) {
                              final item = historyProvider.history[index];
                              final title = item.extractionResult.data['studentName'] ??
                                  item.extractionResult.data['name'] ??
                                  item.fileName;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: InkWell(
                                  onTap: () {
                                    extractionProvider.selectRecentItem(item);
                                    extractionProvider.setRecentModalOpen(false);
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: AppColors.slate200),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 48,
                                          height: 56,
                                          decoration: BoxDecoration(
                                            color: AppColors.slate900,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          alignment: Alignment.center,
                                          child: const Icon(LucideIcons.fileCheck,
                                              color: Colors.white70, size: 20),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.detectedType ?? item.documentType,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.indigo600,
                                                ),
                                              ),
                                              Text(
                                                title.toString(),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.slate800,
                                                ),
                                              ),
                                              Text(
                                                item.fileName,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontFamily: 'monospace',
                                                  color: AppColors.slate500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(LucideIcons.chevronRight,
                                            size: 16, color: AppColors.slate300),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),

                  // Footer Actions
                  if (historyProvider.history.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: AppColors.slate50,
                        border: Border(top: BorderSide(color: AppColors.slate200)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => historyProvider.clearHistory(),
                            icon: const Icon(LucideIcons.trash2,
                                size: 14, color: AppColors.red600),
                            label: const Text('Clear History',
                                style: TextStyle(color: AppColors.red600)),
                          ),
                          OutlinedButton(
                            onPressed: () =>
                                extractionProvider.setRecentModalOpen(false),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
