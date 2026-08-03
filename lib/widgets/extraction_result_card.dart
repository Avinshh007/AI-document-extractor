import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/constants/app_colors.dart';
import '../models/extraction_response.dart';
import '../providers/extraction_provider.dart';
import '../services/export_service.dart';

class ExtractionResultCard extends StatefulWidget {
  final ExtractionResponse result;
  const ExtractionResultCard({super.key, required this.result});

  @override
  State<ExtractionResultCard> createState() => _ExtractionResultCardState();
}

class _ExtractionResultCardState extends State<ExtractionResultCard> {
  bool _isEditing = false;
  String? _copiedKey;
  bool _showRawJson = false;

  void _copyFieldValue(String key, dynamic value) {
    if (value != null) {
      ExportService.copyToClipboard(value.toString());
      setState(() => _copiedKey = key);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _copiedKey = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExtractionProvider>();
    final data = widget.result.data;
    final entries = data.entries.toList();
    final totalCount = entries.length;
    final filledCount = entries.where((e) => e.value != null && e.value.toString().trim().isNotEmpty).length;
    final missingCount = totalCount - filledCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Summary Card
        Container(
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
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.indigo50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.indigo200),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(LucideIcons.sparkles,
                            size: 20, color: AppColors.indigo600),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Extraction Results',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.slate900,
                                ),
                              ),
                              if (widget.result.detectedDocumentType != null) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.emerald50,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.emerald200),
                                  ),
                                  child: Text(
                                    'Detected: ${widget.result.detectedDocumentType}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.emerald700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            'Processed by Gemini 3.6 Flash • Schema: ${provider.currentSchema.name}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.slate500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => ExportService.printDocumentReport(
                          documentType: widget.result.detectedDocumentType ??
                              provider.currentSchema.name,
                          data: data,
                        ),
                        icon: const Icon(LucideIcons.printer, size: 14),
                        label: const Text('Print / PDF'),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          final jsonStr = ExportService.generateJsonString(data);
                          ExportService.copyToClipboard(jsonStr);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Exported JSON copied to clipboard!')),
                          );
                        },
                        icon: const Icon(LucideIcons.download, size: 14),
                        label: const Text('Export JSON'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          final csvStr = ExportService.generateCsvString(data);
                          ExportService.copyToClipboard(csvStr);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Exported CSV copied to clipboard!')),
                          );
                        },
                        icon: const Icon(LucideIcons.fileSpreadsheet, size: 14),
                        label: const Text('CSV'),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => provider.clearImage(),
                        icon: const Icon(LucideIcons.rotateCcw, size: 14),
                        label: const Text('Extract Another'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.indigo600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Metrics Grid
              LayoutBuilder(builder: (context, constraints) {
                final isMobile = constraints.maxWidth < 600;
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollablePhysics(),
                  crossAxisCount: isMobile ? 2 : 4,
                  childAspectRatio: isMobile ? 2.5 : 3.0,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  children: [
                    _buildMetricBox(
                      'FIELDS EXTRACTED',
                      '$filledCount / $totalCount',
                      LucideIcons.checkCircle2,
                      AppColors.emerald600,
                    ),
                    _buildMetricBox(
                      'MISSING / NULL',
                      '$missingCount',
                      LucideIcons.xCircle,
                      AppColors.slate400,
                    ),
                    _buildMetricBox(
                      'LATENCY',
                      '${widget.result.processingTimeMs ?? 850} ms',
                      LucideIcons.clock,
                      AppColors.indigo600,
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.slate50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.slate200),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'MODE',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.slate400,
                                ),
                              ),
                              Text(
                                _isEditing ? 'Editing' : 'View',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.slate800,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(LucideIcons.edit3, size: 16),
                            onPressed: () => setState(() => _isEditing = !_isEditing),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Fields Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'STRUCTURED FIELD DATA',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.slate400,
                letterSpacing: 1.0,
              ),
            ),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    ExportService.copyToClipboard(ExportService.generateJsonString(data));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Raw JSON copied to clipboard!')),
                    );
                  },
                  icon: const Icon(LucideIcons.copy, size: 14),
                  label: const Text('Copy Raw JSON'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => setState(() => _showRawJson = !_showRawJson),
                  icon: const Icon(LucideIcons.code, size: 14),
                  label: const Text('View Schema'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Raw JSON Modal Overlay
        if (_showRawJson)
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppColors.slate900,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Extracted JSON Payload',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(LucideIcons.x, color: Colors.white),
                      onPressed: () => setState(() => _showRawJson = false),
                    ),
                  ],
                ),
                SelectableText(
                  ExportService.generateJsonString(data),
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: AppColors.emerald500,
                  ),
                ),
              ],
            ),
          ),

        // Field Entries Grid
        LayoutBuilder(builder: (context, constraints) {
          final isWide = constraints.maxWidth > 640;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollablePhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isWide ? 2 : 1,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 3.8,
            ),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              final key = entry.key;
              final val = entry.value;
              final isNull = val == null;
              final isHighlight = key.toLowerCase().contains('cgpa') ||
                  key.toLowerCase().contains('result') ||
                  key.toLowerCase().contains('number');

              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isNull ? AppColors.slate50 : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          key.replaceAll(RegExp(r'([A-Z])'), ' \$1').toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.slate400,
                            letterSpacing: 0.5,
                          ),
                        ),
                        if (!isNull && !_isEditing)
                          InkWell(
                            onTap: () => _copyFieldValue(key, val),
                            child: Icon(
                              _copiedKey == key ? LucideIcons.check : LucideIcons.copy,
                              size: 14,
                              color: _copiedKey == key
                                  ? AppColors.emerald600
                                  : AppColors.slate400,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    _isEditing
                        ? TextFormField(
                            initialValue: isNull ? '' : val.toString(),
                            style: const TextStyle(fontSize: 13),
                            onChanged: (newVal) =>
                                provider.updateExtractedDataField(key, newVal),
                          )
                        : isNull
                            ? const Text('null',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontStyle: FontStyle.italic,
                                    color: AppColors.slate400))
                            : Text(
                                val.toString(),
                                style: TextStyle(
                                  fontSize: isHighlight ? 16 : 14,
                                  fontWeight:
                                      isHighlight ? FontWeight.bold : FontWeight.w600,
                                  color: isHighlight
                                      ? AppColors.indigo600
                                      : AppColors.slate800,
                                ),
                              ),
                  ],
                ),
              );
            },
          );
        }),
      ],
    );
  }

  Widget _buildMetricBox(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.slate50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: AppColors.slate400,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: color == AppColors.slate400 ? AppColors.slate800 : color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
