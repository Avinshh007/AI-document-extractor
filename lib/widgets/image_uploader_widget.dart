import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/constants/app_colors.dart';
import '../providers/extraction_provider.dart';
import '../services/file_picker_service.dart';
import '../utils/sample_data.dart';

class ImageUploaderWidget extends StatefulWidget {
  const ImageUploaderWidget({super.key});

  @override
  State<ImageUploaderWidget> createState() => _ImageUploaderWidgetState();
}

class _ImageUploaderWidgetState extends State<ImageUploaderWidget> {
  final FilePickerService _filePickerService = FilePickerService();
  bool _isHovering = false;

  Future<void> _handleFilePick() async {
    final picked = await _filePickerService.pickFile();
    if (picked != null && mounted) {
      context.read<ExtractionProvider>().setImageData(
            base64Data: picked.base64Data,
            mimeType: picked.mimeType,
            fileName: picked.fileName,
          );
    }
  }

  Widget _buildImagePreview(String base64Data, String fileName, ExtractionProvider provider) {
    bool isSvg = base64Data.contains('image/svg+xml');

    Widget imageWidget;
    if (isSvg) {
      final svgRaw = SampleData.generateSampleMarksMemoSvg();
      imageWidget = SvgPicture.string(svgRaw, fit: BoxFit.contain);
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
          child: Text('Document preview', style: TextStyle(color: Colors.white70)),
        );
      }
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(LucideIcons.fileCheck, size: 20, color: AppColors.indigo600),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Document Image Loaded',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.slate900,
                        ),
                      ),
                      Text(
                        fileName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.slate500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () => provider.setZoomOpen(true),
                    icon: const Icon(LucideIcons.zoomIn, size: 14),
                    label: const Text('Zoom'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () => provider.clearImage(),
                    icon: const Icon(LucideIcons.trash2, size: 14, color: AppColors.red600),
                    label: const Text('Change', style: TextStyle(color: AppColors.red600)),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.red50,
                      side: const BorderSide(color: AppColors.red200),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 380,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.slate900,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.slate200),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: imageWidget,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExtractionProvider>();

    if (provider.imageBase64 != null) {
      return _buildImagePreview(provider.imageBase64!, provider.fileName, provider);
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'INPUT SOURCE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.slate400,
                      letterSpacing: 1.0,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Upload clear photo/scan of any marks memo, mark sheet, or document',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.slate500,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () => provider.setCameraOpen(true),
                    icon: const Icon(LucideIcons.camera, size: 14, color: AppColors.indigo600),
                    label: const Text('Camera'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      final samples = SampleData.getSampleDocuments();
                      final match = samples.firstWhere(
                        (s) => s.documentType == provider.selectedTypeId,
                        orElse: () => samples.first,
                      );
                      provider.selectSampleDocument(match);
                    },
                    icon: const Icon(LucideIcons.sparkles, size: 14, color: AppColors.indigo600),
                    label: const Text('Try Sample', style: TextStyle(color: AppColors.indigo700)),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.indigo50,
                      side: const BorderSide(color: AppColors.indigo200),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Dropzone Container
          MouseRegion(
            onEnter: (_) => setState(() => _isHovering = true),
            onExit: (_) => setState(() => _isHovering = false),
            child: InkWell(
              onTap: _handleFilePick,
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                decoration: BoxDecoration(
                  color: _isHovering
                      ? AppColors.indigo50.withOpacity(0.5)
                      : AppColors.slate50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _isHovering ? AppColors.indigo400 : AppColors.slate300,
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.indigo100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        LucideIcons.upload,
                        size: 24,
                        color: AppColors.indigo600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Upload document image or select file',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slate800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Supports JPG, PNG, WEBP, or PDF (Up to 20MB)',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.slate400,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _handleFilePick,
                      icon: const Icon(LucideIcons.upload, size: 14, color: AppColors.indigo600),
                      label: const Text('Select File'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
