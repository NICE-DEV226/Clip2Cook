import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../app/theme/app_theme.dart';

class AiAnalysisPage extends StatefulWidget {
  const AiAnalysisPage({super.key});

  @override
  State<AiAnalysisPage> createState() => _AiAnalysisPageState();
}

class _AiAnalysisPageState extends State<AiAnalysisPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? AppTheme.offWhite
          : const Color(0xFF221910),
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            _buildTopBar(),
            
            // Main Content
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Panda Chef with Platforms
                  _buildPandaChefPlatforms(),
                  
                  // Description
                  _buildDescription(),
                ],
              ),
            ),
            
            // Page Indicators
            _buildPageIndicators(),
            
            // Action Button
            _buildActionButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          GestureDetector(
            onTap: () {
              context.go('/onboarding/recipe-ready');
            },
            child: Text(
              'Skip',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: const Color(0xFF9b734b),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPandaChefPlatforms() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        child: AspectRatio(
          aspectRatio: 1.0,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.white
                  : const Color(0xFF2d2116),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Grid Background
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Theme.of(context).brightness == Brightness.light
                          ? Colors.white.withOpacity(0.1)
                          : Colors.white.withOpacity(0.2),
                    ),
                    child: CustomPaint(
                      painter: GridPainter(),
                    ),
                  ),
                ),
                
                // Panda Chef Image
                Center(
                  child: Container(
                    width: 192,
                    height: 192,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppTheme.mandarinOrange.withOpacity(0.2),
                        width: 4,
                      ),
                      image: const DecorationImage(
                        image: NetworkImage(
                          'https://lh3.googleusercontent.com/aida-public/AB6AXuDm6XnIQm3oN1wE0id6w19w-J7jGVQVDdVtphqoP3GrN9pklHjd9kHNA714lJfkkgncql_6e18KDas4bmb4eCxCWMC_CkHGtLHukdqjY8xWb5MBAu3fq2Hnxe0ofkjpPyMN_LYjGHH8VsInTS_4hR9ysh3TdX917ShCD4_DxweoXOb6wLC92oPug7f-QiuppIdfcuqU76-aN0JOUNRKwys-3RVQjrReacMpHVspCF1E3jAmoJYwF6jxay-Pf_lx-xdtA9wWtYytLyg',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                
                // Platform Icons
                Positioned(
                  top: 96,
                  left: 32,
                  child: _buildPlatformIcon(
                    Icons.play_circle,
                    'play_circle',
                    Colors.white,
                    const Color(0xFFe76d08),
                    -12,
                  ),
                ),
                
                Positioned(
                  top: 48,
                  right: 40,
                  child: _buildPlatformIcon(
                    Icons.video_library,
                    'video_library',
                    Colors.white,
                    const Color(0xFFe76d08),
                    8,
                  ),
                ),
                
                Positioned(
                  top: 128,
                  right: 48,
                  child: _buildPlatformIcon(
                    Icons.smart_display,
                    'smart_display',
                    Colors.white,
                    const Color(0xFFe76d08),
                    -5,
                  ),
                ),
                
                Positioned(
                  bottom: 112,
                  left: 48,
                  child: _buildPlatformIcon(
                    Icons.tiktok,
                    'tiktok',
                    Colors.white,
                    const Color(0xFFe76d08),
                    10,
                  ),
                ),
                
                Positioned(
                  bottom: 80,
                  right: 80,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.mandarinOrange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppTheme.mandarinOrange.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      Symbols.insights,
                      color: AppTheme.mandarinOrange,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlatformIcon(IconData iconData, String iconName, Color bgColor, Color iconColor, double rotation) {
    return Transform.rotate(
      angle: rotation * 3.14159 / 180,
      child: Container(
        width: 56,
        height: 48,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.light
                ? Colors.grey[100]!
                : Colors.grey[700]!,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          iconName == 'tiktok' ? Icons.tiktok : iconData,
          color: iconColor,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildDescription() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        children: [
          Text(
            'YouTube or TikTok.\nI\'ve got you covered.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: Theme.of(context).brightness == Brightness.light
                  ? AppTheme.chocolateBrown
                  : Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Paste any video link or upload. Our AI Panda Chef decodes recipes from your favorite platforms instantly.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: const Color(0xFF9b734b),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageIndicators() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: AppTheme.mandarinOrange.withOpacity(0.2),
            ),
          ),
          Container(
            width: 24,
            height: 10,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: AppTheme.mandarinOrange,
            ),
          ),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: AppTheme.mandarinOrange.withOpacity(0.2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: ElevatedButton(
        onPressed: () {
          context.go('/onboarding/recipe-ready');
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.mandarinOrange,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 8,
          shadowColor: AppTheme.mandarinOrange.withOpacity(0.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Next',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Symbols.chevron_right,
              color: Colors.white,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.withOpacity(0.2)
      ..strokeWidth = 0.5;
    
    const spacing = 20.0;
    
    // Draw vertical lines
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }
    
    // Draw horizontal lines
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
