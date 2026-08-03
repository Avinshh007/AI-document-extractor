import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/constants/app_colors.dart';
import '../providers/extraction_provider.dart';
import '../utils/sample_data.dart';

class SampleSelector extends StatelessWidget {
  const SampleSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExtractionProvider>();
    final samples = SampleData.getSampleDocuments();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.amber50.withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.amber200.withOpacity(0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(LucideIcons.sparkles, size: 14, color: AppColors.amber600),
                  SizedBox(width: 6),
                  Text(
                    'QUICK TEST SAMPLE DOCUMENTS',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.amber900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Text(
                'Click to instantly test Gemini extraction',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.amber700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 600;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollablePhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isWide ? 5 : 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.1,
                ),
                itemCount: samples.length,
                itemBuilder: (context, index) {
                  final sample = samples[index];
                  final isMatchingType = sample.documentType == provider.selectedTypeId;

                  return InkWell(
                    onTap: () => provider.selectSampleDocument(sample),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isMatchingType
                            ? AppColors.amber100.withOpacity(0.8)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isMatchingType
                              ? AppColors.amber400
                              : AppColors.amber200.withOpacity(0.8),
                          width: isMatchingType ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: AppColors.slate100,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.slate200),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: SvgPicture.string(
                                  SampleData.generateSampleMarksMemoSvg(),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            sample.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.slate800,
                            ),
                          ),
                          const Text(
                            'Test Sample',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.amber700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
