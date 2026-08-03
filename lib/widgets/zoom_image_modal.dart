import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/constants/app_colors.dart';
import '../providers/extraction_provider.dart';
import '../utils/sample_data.dart';

class ZoomImageModal extends StatelessWidget {
  const ZoomImageModal({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExtractionProvider>();

    if (!provider.isZoomOpen || provider.imageBase64 == null) {
      return const SizedBox.shrink();
    }

    final base64Data = provider.imageBase64!;
    bool isSvg = base64Data.contains('image/svg+xml');

    Widget imageWidget;
    if (isSvg) {
      imageWidget = SvgPicture.string(
        SampleData.generateSampleMarksMemoSvg(),
        fit: BoxFit.contain,
      );
    } else {
      String cleanBase64 = base64Data;
      if (base64Data.contains('base64,')) {
        cleanBase64 = base64Data.split('base64,')[1];
      }
      try {
        final bytes = base64Decode(cleanBase64);
        imageWidget = Image.memory(bytes, fit: BoxFit.contain);
      } catch (e) {
        imageWidget = const Center(
          child: Text('Image Preview', style: TextStyle(color: Colors.white)),
        );
      }
    }

    return Material(
      color: Colors.black.withOpacity(0.85),
      child: Center(
        child: Container(
          maxWidth: 900,
          margin: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.slate900,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.slate800),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      provider.fileName,
                      style: const TextStyle(
                        color: AppColors.slate300,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(LucideIcons.x, color: Colors.white),
                      onPressed: () => provider.setZoomOpen(false),
                    ),
                  ],
                ),
              ),
              Container(
                height: 520,
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                child: InteractiveViewer(
                  child: imageWidget,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
