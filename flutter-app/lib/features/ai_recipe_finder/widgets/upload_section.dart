import 'package:flutter/material.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/glass_card.dart';

class UploadSection extends StatelessWidget {
  final Function(String path) onVideoSelected;

  const UploadSection({
    super.key,
    required this.onVideoSelected,
  });

  Future<void> _pickVideo(BuildContext context) async {
    final picker = ImagePicker();
    try {
      final XFile? video = await picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 5),
      );
      if (video != null) {
        onVideoSelected(video.path);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error selecting video: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(32),
      opacity: 0.6,
      child: Column(
        children: [
          // Magic Icon with Pulse-like Glow
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.mandarinOrange, AppTheme.mandarinOrangeDark],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.mandarinOrange.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Symbols.auto_fix_high,
              color: Colors.white,
              size: 40,
              weight: 300,
            ),
          ),
          
          const SizedBox(height: 24),
          
          Text(
            'Magic Upload',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Upload a cooking video and let AI extract the recipe, ingredients, and steps.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 32),
          
          ElevatedButton.icon(
            onPressed: () => _pickVideo(context),
            icon: const Icon(Icons.upload_file),
            label: const Text('Select Video'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(200, 56),
            ),
          ),
        ],
      ),
    );
  }
}
