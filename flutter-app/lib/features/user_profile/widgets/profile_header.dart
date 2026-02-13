import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/glass_card.dart';
import '../../../data/providers/user_provider.dart';
import '../../../services/upload_service.dart';
import '../../../services/api_config.dart';

class ProfileHeader extends StatefulWidget {
  final Map<String, dynamic>? userData;
  final bool isLoading;
  final VoidCallback? onPhotoUpdated;

  const ProfileHeader({
    super.key,
    this.userData,
    this.isLoading = false,
    this.onPhotoUpdated,
  });

  @override
  State<ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends State<ProfileHeader> {
  final ImagePicker _picker = ImagePicker();
  final UploadService _uploadService = UploadService();
  bool _isUploading = false;
  String? _localImagePath;

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassCard(
        borderRadius: 24,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('UPDATE AVATAR', style: TextStyle(color: Colors.white24, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 2)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSourceOption(Icons.camera_alt_rounded, 'Camera', ImageSource.camera),
                _buildSourceOption(Icons.photo_library_rounded, 'Gallery', ImageSource.gallery),
              ],
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    try {
      final XFile? image = await _picker.pickImage(source: source, maxWidth: 1024, maxHeight: 1024, imageQuality: 85);
      if (image == null) return;

      setState(() {
        _isUploading = true;
        _localImagePath = image.path;
      });

      final avatarUrl = await _uploadService.uploadAvatar(File(image.path));
      if (avatarUrl != null && mounted) {
        widget.onPhotoUpdated?.call();
      } else if (mounted) {
        setState(() => _localImagePath = null);
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Widget _buildSourceOption(IconData icon, String label, ImageSource source) {
    return GestureDetector(
      onTap: () => Navigator.pop(context, source),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) return const Center(child: CircularProgressIndicator(color: AppTheme.mandarinOrange));

    final name = widget.userData?['name'] ?? 'Chef';
    final email = widget.userData?['email'] ?? 'chef@clip2cook.com';
    final avatarUrl = widget.userData?['avatarUrl'] as String?;
    final isPremium = context.watch<UserProvider>().isPremium;
    
    String? fullAvatarUrl;
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      fullAvatarUrl = avatarUrl.startsWith('http') ? avatarUrl : '${ApiConfig.baseUrl.split('/api/v1').first}$avatarUrl';
    }
    
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Hero(
              tag: 'user-avatar',
              child: Container(
                width: 120,
                height: 120,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.mandarinOrange.withOpacity(0.3), width: 2),
                ),
                child: ClipOval(
                  child: _isUploading
                      ? Container(color: Colors.black26, child: const Center(child: CircularProgressIndicator(color: AppTheme.mandarinOrange)))
                      : _localImagePath != null
                          ? Image.file(File(_localImagePath!), fit: BoxFit.cover)
                          : fullAvatarUrl != null
                              ? Image.network(fullAvatarUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _buildDefaultAvatar())
                              : _buildDefaultAvatar(),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: _pickImage,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color: AppTheme.mandarinOrange, shape: BoxShape.circle),
                  child: const Icon(Icons.camera_enhance_rounded, color: Colors.white, size: 16),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              name,
              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.5),
            ),
            if (isPremium) ...[
              const SizedBox(width: 8),
              const Icon(Icons.stars_rounded, color: AppTheme.mandarinOrange, size: 18),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Text(
          email,
          style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: Colors.white.withOpacity(0.05),
      child: Icon(Icons.person_rounded, color: Colors.white.withOpacity(0.1), size: 48),
    );
  }
}
