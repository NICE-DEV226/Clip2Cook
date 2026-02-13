import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/gradient_scaffold.dart';
import '../../../app/widgets/glass_card.dart';
import '../../../services/auth_service.dart';

class RecipeReadyPage extends StatefulWidget {
  const RecipeReadyPage({super.key});

  @override
  State<RecipeReadyPage> createState() => _RecipeReadyPageState();
}

class _RecipeReadyPageState extends State<RecipeReadyPage> {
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
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 32),
                    
                    // Headline
                    _buildHeadline(),
                    
                    const SizedBox(height: 48),
                    
                    // Recipe Card Illustration
                    _buildRecipeIllustration(),
                    
                    const SizedBox(height: 64),
                    
                    // Features List
                    _buildFeaturesList(),
                    
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            
            // Footer section with indicator and button
            _buildFooterActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white60, size: 20),
          ),
          const Badge(
            label: Text('PHASE 3', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
            backgroundColor: AppTheme.mandarinOrange,
          ),
        ],
      ),
    );
  }

  Widget _buildHeadline() {
    return Column(
      children: [
        Text(
          'YOUR CULINARY\nOPS ARE READY',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: -1,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Your first recipe has been analyzed and is ready for execution.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 16,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildRecipeIllustration() {
    return Container(
      height: 240,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Glow
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.mandarinOrange.withOpacity(0.2),
                  blurRadius: 100,
                  spreadRadius: 20,
                ),
              ],
            ),
          ),
          
          // Main Card
          Transform.rotate(
            angle: -0.05,
            child: GlassCard(
              borderRadius: 24,
              padding: EdgeInsets.zero,
              child: Container(
                width: 200,
                height: 220,
                child: Column(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                        ),
                        child: const Center(
                          child: Icon(Icons.restaurant_rounded, color: Colors.white24, size: 48),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(width: 80, height: 8, decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(4))),
                            const SizedBox(height: 8),
                            Container(width: 120, height: 8, decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(4))),
                            const Spacer(),
                            Row(
                              children: List.generate(5, (i) => Icon(Icons.star_rounded, size: 10, color: i < 4 ? AppTheme.mandarinOrange : Colors.white12)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Floating Success Icon
          Positioned(
            right: 40,
            top: 20,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(color: AppTheme.basilGreen, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)]),
              child: const Icon(Icons.check_rounded, color: Colors.white, size: 28),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesList() {
    final features = [
      {'icon': Icons.timer_outlined, 'text': 'Interactive Timer Integration'},
      {'icon': Icons.format_list_bulleted_rounded, 'text': 'Filtered Instruction Logic'},
      {'icon': Icons.analytics_outlined, 'text': 'Deep Nutritional Breakdown'},
    ];

    return Column(
      children: features.map((f) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          borderRadius: 16,
          child: Row(
            children: [
              Icon(f['icon'] as IconData, color: AppTheme.mandarinOrange, size: 20),
              const SizedBox(width: 16),
              Text(
                f['text'] as String,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildFooterActions() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _dot(false),
              _dot(false),
              _dot(true),
            ],
          ),
          const SizedBox(height: 32),
          
          // Action Button
          ElevatedButton(
            onPressed: () async {
              final authService = AuthService();
              await authService.completeOnboarding();
              await authService.markAppLaunched();
              if (!mounted) return;
              
              final loggedIn = await authService.isLoggedIn();
              if (loggedIn) {
                context.go('/ai-recipe-finder');
              } else {
                context.go('/auth/login');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.mandarinOrange,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 64),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 8,
              shadowColor: AppTheme.mandarinOrange.withOpacity(0.4),
            ),
            child: const Text('DEPLOY TO KITCHEN', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1)),
          ),
        ],
      ),
    );
  }

  Widget _dot(bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: active ? 24 : 8,
      decoration: BoxDecoration(
        color: active ? AppTheme.mandarinOrange : Colors.white24,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
