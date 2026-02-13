import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/gradient_scaffold.dart';
import '../../../app/widgets/glass_card.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            _buildTopBar(context),
            
            // Main Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 48),
                    
                    // Headline
                    _buildHeadline(),
                    
                    const SizedBox(height: 40),
                    
                    // Illustration / Hero Area
                    _buildHeroArea(),
                    
                    const SizedBox(height: 40),
                    
                    // Description
                    _buildDescription(),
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

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/logo.png',
                height: 32,
                errorBuilder: (_, __, ___) => const Icon(Icons.restaurant_menu, color: AppTheme.mandarinOrange),
              ),
              const SizedBox(width: 12),
              const Text(
                'Clip2Cook',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () => context.go('/onboarding/ai-analysis'),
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
            'VIDEO TO RECIPE',
            style: TextStyle(
              color: AppTheme.mandarinOrange,
              fontWeight: FontWeight.w900,
              fontSize: 14,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Cook Like a Pro\nWith AI Magic',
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

  Widget _buildHeroArea() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Glow
          Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.mandarinOrange.withOpacity(0.15),
                  blurRadius: 100,
                  spreadRadius: 20,
                ),
              ],
            ),
          ),
          
          // Main Illustration
          GlassCard(
            padding: EdgeInsets.zero,
            borderRadius: 32,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                image: const DecorationImage(
                  image: NetworkImage(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuB2_taC3wH0Pq5YTvh_lqhAms_UG7ByR3qJfvnFnnqGZVNSR1KZYIONvxZvr8lciotpIoWaBEH3DbpSJ3hCvE4Uj2ABtvmUAWsNqHCb902xEpkQP3NyTRU3Lk3wT0Q72NVkrUnwcIytXeNbAPMxinZzZtCRXLSA13tquygyFKlakDXxDYjoa0W1rU7xfxdlIqkuJOABX7eQTTzlrFtLzmUuXNfJZdnVFRjcrIpuIhnxuI6bf0PuKjPDXTrRRiMKO3t3Hjw9_HYT004',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          
          // Floating Badge
          Positioned(
            bottom: -10,
            right: 10,
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.bolt, color: AppTheme.mandarinOrange, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Instant Extract',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Text(
        'The smartest way to turn cooking videos from TikTok & YouTube into detailed, shareable recipes.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: Colors.white.withOpacity(0.6),
          height: 1.6,
        ),
      ),
    );
  }

  Widget _buildPageIndicators() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _indicator(true),
          const SizedBox(width: 8),
          _indicator(false),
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
        onPressed: () => context.go('/onboarding/ai-analysis'),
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
              'Get Started',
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
