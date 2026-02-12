import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../app/theme/app_theme.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? AppTheme.offWhite
          : const Color(0xFF221910),
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            _buildTopBar(context),
            
            // Main Content
            Expanded(
              child: Column(
                children: [
                  const SizedBox(height: 32),
                  
                  // Headline
                  _buildHeadline(),
                  
                  // Clip2Cook Illustration
                  _buildClip2CookIllustration(),
                  
                  // Description
                  _buildDescription(),
                ],
              ),
            ),
            
            // Page Indicators
            _buildPageIndicators(),
            
            // Action Button
            _buildActionButton(),
            
            // Home Indicator
            _buildHomeIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const SizedBox(width: 48), // Spacer for symmetry
          Expanded(
            child: Center(
              child: Text(
                'Clip2Cook',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).brightness == Brightness.light
                      ? AppTheme.chocolateBrown
                      : Colors.white,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              // Handle skip
              context.go('/onboarding/ai-analysis');
            },
            child: Text(
              'Skip',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).brightness == Brightness.light
                    ? AppTheme.chocolateBrown.withOpacity(0.6)
                    : Colors.white.withOpacity(0.6),
                fontWeight: FontWeight.w500,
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
      child: Text(
        'Turn any cooking video\ninto a real recipe',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).brightness == Brightness.light
              ? AppTheme.chocolateBrown
              : Colors.white,
          height: 1.2,
        ),
      ),
    );
  }

  Widget _buildClip2CookIllustration() {
    return Expanded(
      child: Center(
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 340),
          child: AspectRatio(
            aspectRatio: 1.0,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Clip2Cook Image
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    image: const DecorationImage(
                      image: NetworkImage(
                        'https://lh3.googleusercontent.com/aida-public/AB6AXuB2_taC3wH0Pq5YTvh_lqhAms_UG7ByR3qJfvnFnnqGZVNSR1KZYIONvxZvr8lciotpIoWaBEH3DbpSJ3hCvE4Uj2ABtvmUAWsNqHCb902xEpkQP3NyTRU3Lk3wT0Q72NVkrUnwcIytXeNbAPMxinZzZtCRXLSA13tquygyFKlakDXxDYjoa0W1rU7xfxdlIqkuJOABX7eQTTzlrFtLzmUuXNfJZdnVFRjcrIpuIhnxuI6bf0PuKjPDXTrRRiMKO3t3Hjw9_HYT004',
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                
                // Smartphone Mockup
                Positioned(
                  bottom: 48,
                  right: 32,
                  child: Container(
                    width: 96,
                    height: 176,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppTheme.chocolateBrown,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: NetworkImage(
                              'https://lh3.googleusercontent.com/aida-public/AB6AXuDSGSH0XAyZYWY9wvk1iGxM6haxaoxx1bI2gySmctwXRPiAFSffYgCjFy7_LDg7I9hOLXV-hvPxwAJb3JnSaKfSYASG5RqS9KZkgTBOAbACYxXiQ3q3D6d6npQXFG6aH22ShFtqpn9USlx4xfhKWA8hCro_iXMXyR73efr9Jxv8MK374KMRqDonV9k3dDExqhdUl9TcQfubTw5cUhOReyd8_4rDIX0kWxP8lkI75E_eqnDLbItAN8rqEg8TvGyRFVss-dtTV0M41pE',
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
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

  Widget _buildDescription() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      child: Text(
        'Clip2Cook uses AI to extract ingredients and steps from your favorite social media clips instantly.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: Theme.of(context).brightness == Brightness.light
              ? AppTheme.chocolateBrown.withOpacity(0.8)
              : Colors.white.withOpacity(0.8),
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
          Container(
            width: 24,
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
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
          context.go('/onboarding/ai-analysis');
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
              'Get Started',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Symbols.arrow_forward,
              color: Colors.white,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeIndicator() {
    return Container(
      width: 128,
      height: 4,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        color: Theme.of(context).brightness == Brightness.light
            ? AppTheme.chocolateBrown.withOpacity(0.1)
            : Colors.white.withOpacity(0.1),
      ),
    );
  }
}
