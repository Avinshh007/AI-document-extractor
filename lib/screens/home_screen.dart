import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/constants/app_colors.dart';
import '../providers/extraction_provider.dart';
import '../providers/recent_history_provider.dart';
import '../widgets/navbar_widget.dart';
import '../widgets/document_type_selector.dart';
import '../widgets/sample_selector.dart';
import '../widgets/image_uploader_widget.dart';
import '../widgets/camera_capture_modal.dart';
import '../widgets/extraction_result_card.dart';
import '../widgets/recent_extractions_modal.dart';
import '../widgets/zoom_image_modal.dart';
import '../widgets/footer_status_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExtractionProvider>();
    final historyProvider = context.read<RecentHistoryProvider>();

    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: const NavbarWidget(),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1280),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Document Category Selector
                          const DocumentTypeSelector(),
                          const SizedBox(height: 20),

                          // Quick Sample Selector
                          const SampleSelector(),
                          const SizedBox(height: 20),

                          // Upload / Target Schema & Extract Action Panel
                          if (provider.extractionResult == null)
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final isWide = constraints.maxWidth > 900;
                                return Flex(
                                  direction: isWide ? Axis.horizontal : Axis.vertical,
                                  cross: isWide
                                      ? CrossAxisAlignment.start
                                      : CrossAxisAlignment.stretch,
                                  children: [
                                    // Left: Upload or Image Preview
                                    Expanded(
                                      flex: isWide ? 7 : 0,
                                      child: const ImageUploaderWidget(),
                                    ),
                                    if (isWide) const SizedBox(width: 24) else const SizedBox(height: 20),

                                    // Right: Target Schema & Extract Button
                                    Expanded(
                                      flex: isWide ? 5 : 0,
                                      child: Container(
                                        padding: const EdgeInsets.all(20),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: AppColors.slate200),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'TARGET SCHEMA',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.slate400,
                                                letterSpacing: 1.0,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            const Text(
                                              'Gemini extracts these fields with key-value precision',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: AppColors.slate500,
                                              ),
                                            ),
                                            const Divider(
                                                height: 24, color: AppColors.slate100),

                                            // Target Fields Info
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceBetween,
                                              children: [
                                                RichText(
                                                  text: TextSpan(
                                                    style: const TextStyle(
                                                        fontSize: 12,
                                                        color: AppColors.slate500),
                                                    children: [
                                                      const TextSpan(text: 'Document: '),
                                                      TextSpan(
                                                        text: provider.currentSchema.name,
                                                        style: const TextStyle(
                                                            fontWeight: FontWeight.bold,
                                                            color: AppColors.slate800),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Text(
                                                  '${provider.currentSchema.fields.length} fields',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: AppColors.indigo600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 12),

                                            // Pills Wrap
                                            ConstrainedBox(
                                              constraints:
                                                  const BoxConstraints(maxHeight: 200),
                                              child: SingleChildScrollView(
                                                child: Wrap(
                                                  spacing: 6,
                                                  runSpacing: 6,
                                                  children: [
                                                    ...provider.currentSchema.fields
                                                        .map((f) => Container(
                                                              padding: const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal: 10,
                                                                  vertical: 6),
                                                              decoration: BoxDecoration(
                                                                color: AppColors.slate50,
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                        6),
                                                                border: Border.all(
                                                                    color: AppColors
                                                                        .slate200),
                                                              ),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize.min,
                                                                children: [
                                                                  const Icon(
                                                                      LucideIcons
                                                                          .checkCircle2,
                                                                      size: 12,
                                                                      color: AppColors
                                                                          .indigo600),
                                                                  const SizedBox(
                                                                      width: 6),
                                                                  Text(
                                                                    f.label,
                                                                    style:
                                                                        const TextStyle(
                                                                      fontSize: 11,
                                                                      fontWeight:
                                                                          FontWeight.bold,
                                                                      color: AppColors
                                                                          .slate700,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            )),
                                                    if (provider.selectedTypeId ==
                                                        'auto_detect')
                                                      Container(
                                                        width: double.infinity,
                                                        padding: const EdgeInsets.all(10),
                                                        decoration: BoxDecoration(
                                                          color: AppColors.indigo50
                                                              .withOpacity(0.8),
                                                          borderRadius:
                                                              BorderRadius.circular(8),
                                                          border: Border.all(
                                                              color:
                                                                  AppColors.indigo200),
                                                        ),
                                                        child: const Text(
                                                          '✨ Auto-detect mode will dynamically identify all document attributes',
                                                          style: TextStyle(
                                                            fontSize: 12,
                                                            fontWeight: FontWeight.w500,
                                                            color: AppColors.indigo700,
                                                            fontStyle: FontStyle.italic,
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 20),

                                            // Extract Details Button
                                            SizedBox(
                                              width: double.infinity,
                                              height: 48,
                                              child: ElevatedButton(
                                                onPressed: (provider.imageBase64 ==
                                                            null ||
                                                        provider.isExtracting)
                                                    ? null
                                                    : () => provider.runExtraction(
                                                        historyProvider),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: AppColors.indigo600,
                                                  disabledBackgroundColor:
                                                      AppColors.slate200,
                                                ),
                                                child: provider.isExtracting
                                                    ? const Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment.center,
                                                        children: [
                                                          SizedBox(
                                                            width: 18,
                                                            height: 18,
                                                            child:
                                                                CircularProgressIndicator(
                                                              strokeWidth: 2,
                                                              color: Colors.white,
                                                            ),
                                                          ),
                                                          SizedBox(width: 10),
                                                          Text('EXTRACTING DETAILS...',
                                                              style: TextStyle(
                                                                  letterSpacing: 0.5)),
                                                        ],
                                                      )
                                                    : const Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment.center,
                                                        children: [
                                                          Icon(LucideIcons.fileSearch,
                                                              size: 18),
                                                          SizedBox(width: 8),
                                                          Text('EXTRACT DETAILS',
                                                              style: TextStyle(
                                                                  letterSpacing: 0.5)),
                                                        ],
                                                      ),
                                              ),
                                            ),
                                            if (provider.imageBase64 == null)
                                              const Padding(
                                                padding: EdgeInsets.only(top: 8.0),
                                                child: Center(
                                                  child: Text(
                                                    'Upload an image or select a sample document to start.',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: AppColors.slate400,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),

                          // Extraction Error Banner
                          if (provider.errorMessage != null) ...[
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.red50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.red200),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(LucideIcons.alertTriangle,
                                      color: AppColors.red600, size: 20),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'EXTRACTION ERROR',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.red900,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          provider.errorMessage!,
                                          style: const TextStyle(
                                              fontSize: 12, color: AppColors.red700),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => provider.dismissError(),
                                    child: const Text('Dismiss',
                                        style: TextStyle(
                                            color: AppColors.red600,
                                            decoration: TextDecoration.underline)),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          // Results View
                          if (provider.extractionResult != null) ...[
                            const SizedBox(height: 20),
                            ExtractionResultCard(result: provider.extractionResult!),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Bottom Status Bar
              const FooterStatusBar(),
            ],
          ),

          // Modals & Overlay Drawers
          const CameraCaptureModal(),
          const RecentExtractionsModal(),
          const ZoomImageModal(),
        ],
      ),
    );
  }
}
