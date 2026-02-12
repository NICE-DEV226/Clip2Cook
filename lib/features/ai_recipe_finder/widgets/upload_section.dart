import 'package:flutter/material.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../app/theme/app_theme.dart';

class UploadSection extends StatelessWidget {
  final VoidCallback onVideoSelected;

  const UploadSection({
    super.key,
    required this.onVideoSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.mandarinOrange.withOpacity(0.3),
          width: 2,
          style: BorderStyle.solid,
        ),
        color: AppTheme.mandarinOrange.withOpacity(0.05),
      ),
      child: Column(
        children: [
          // Magic Icon
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppTheme.mandarinOrange,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.mandarinOrange.withOpacity(0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Symbols.auto_fix_high,
              color: Colors.white,
              size: 36,
              weight: 300,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Title and Description
          Column(
            children: [
              Text(
                'Magic Upload',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.chocolateBrown,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Upload a cooking video and let AI extract the recipe, ingredients, and steps.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.chocolateBrownLight,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Select Video Button
          ElevatedButton(
            onPressed: onVideoSelected,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.mandarinOrange,
              foregroundColor: Colors.white,
              minimumSize: const Size(180, 56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              elevation: 8,
              shadowColor: AppTheme.mandarinOrange.withOpacity(0.25),
            ),
            child: Text(
              'Select Video',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
