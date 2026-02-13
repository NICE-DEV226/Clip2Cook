import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/gradient_scaffold.dart';
import '../../../app/widgets/glass_card.dart';

class AiAnalysisPage extends StatefulWidget {
  const AiAnalysisPage({super.key});

  @override
  State<AiAnalysisPage> createState() => _AiAnalysisPageState();
}

class _AiAnalysisPageState extends State<AiAnalysisPage> {
  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            _buildTopBar(),
            
            // Main Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    
                    // Headline
                    _buildHeadline(),
                    
                    const SizedBox(height: 40),
                    
                    // Immersive Illustration
                    _buildImmersiveIllustration(),
                    
                    const SizedBox(height: 40),
                    
                    // Platform Pills
                    _buildPlatformPills(),
                    
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            
            // Page Indicators
            _buildPageIndicators(),
            
            // Action Button
            _buildActionButton(),
            
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => context.go('/onboarding/recipe-ready'),
            child: Text(
              'Skip',
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeadline() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Text(
            'MULTI-PLATFORM',
            style: TextStyle(
              color: AppTheme.mandarinOrange,
              fontWeight: FontWeight.w900,
              fontSize: 14,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Works Where\nYou Browse',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w900,
              height: 1.1,
              letterSpacing: -1.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImmersiveIllustration() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Stack(
        alignment: Alignment.center,
        children: [
           // Animated Background Glow
          Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.mandarinOrange.withOpacity(0.1),
                  blurRadius: 120,
                  spreadRadius: 30,
                ),
              ],
            ),
          ),
          
          GlassCard(
            borderRadius: 40,
            padding: EdgeInsets.zero,
            child: Container(
              height: 320,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(40),
                image: const DecorationImage(
                  image: NetworkImage(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuDm6XnIQm3oN1wE0id6w19w-J7jGVQVDdVtphqoP3GrN9pklHjd9kHNA714lJfkkgncql_6e18KDas4bmb4eCxCWMC_CkHGtLHukdqjY8xWb5MBAu3fq2Hnxe0ofkjpPyMN_LYjGHH8VsInTS_4hR9ysh3TdX917ShCD4_DxweoXOb6wLC92oPug7f-QiuppIdfcuqU76-aN0JOUNRKwys-3RVQjrReacMpHVspCF1E3jAmoJYwF6jxay-Pf_lx-xdtA9wWtYytLyg',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          
          // Floating Analysis Badge
          Positioned(
            top: 20,
            left: 20,
            child: GlassCard(
              padding: const EdgeInsets.all(12),
              child: const Icon(Icons.auto_awesome, color: AppTheme.mandarinOrange, size: 24),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlatformPills() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _platformPill('YouTube', Icons.play_circle),
              const SizedBox(width: 12),
              _platformPill('TikTok', Icons.tiktok),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _platformPill('Instagram', Icons.camera_alt),
              const SizedBox(width: 12),
              _platformPill('Pinterest', Icons.push_pin),
            ],
          ),
        ],
      ),
    );
  }

  Widget _platformPill(String label, IconData icon) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white70, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Colors.white70,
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
          _indicator(false),
          const SizedBox(width: 8),
          _indicator(true),
          const SizedBox(width: 8),
          _indicator(false),
        ],
      ),
    );
  }

  Widget _indicator(bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: active ? 32 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: active ? AppTheme.mandarinOrange : Colors.white24,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildActionButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: ElevatedButton(
        onPressed: () => context.go('/onboarding/recipe-ready'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.mandarinOrange,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 64),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 8,
          shadowColor: AppTheme.mandarinOrange.withOpacity(0.4),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Next Step',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.arrow_forward_rounded),
          ],
        ),
      ),
    );
  }
}
