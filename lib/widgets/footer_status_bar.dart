import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../providers/extraction_provider.dart';

class FooterStatusBar extends StatelessWidget {
  const FooterStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ExtractionProvider>().isBackendOnline;

    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      color: AppColors.slate900,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isOnline ? AppColors.emerald500 : AppColors.red500,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                isOnline ? 'Backend Online' : 'Backend Offline',
                style: const TextStyle(
                  color: AppColors.slate400,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 16),
              const Text(
                'Node.js Express',
                style: TextStyle(
                  color: AppColors.slate400,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 16),
              const Text(
                AppStrings.modelName,
                style: TextStyle(
                  color: AppColors.slate400,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Row(
            children: [
              Text(
                'Version ${AppStrings.appVersion}',
                style: TextStyle(
                  color: AppColors.slate400,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 16),
              Text(
                AppStrings.copyright,
                style: TextStyle(
                  color: AppColors.slate400,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
