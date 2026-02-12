import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../app/theme/app_theme.dart';
import '../../../services/auth_service.dart';

class RecipeReadyPage extends StatefulWidget {
  const RecipeReadyPage({super.key});

  @override
  State<RecipeReadyPage> createState() => _RecipeReadyPageState();
}

class _RecipeReadyPageState extends State<RecipeReadyPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? AppTheme.offWhite
          : const Color(0xFF221810),
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            _buildTopBar(),
            
            // Hero Section
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Panda Chef with Success
                  _buildPandaChefSuccess(),
                  
                  // Headline
                  _buildHeadline(),
                  
                  // Description
                  _buildDescription(),
                ],
              ),
            ),
            
            // Footer Actions
            _buildFooterActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 40), // Spacer for symmetry
          Row(
            children: [
              Icon(
                Symbols.auto_awesome,
                color: AppTheme.mandarinOrange,
                size: 20,
                fill: 1,
              ),
              const SizedBox(width: 4),
              Text(
                'Chef Panda AI',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppTheme.mandarinOrange,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: () {
              context.go('/ai-recipe-finder');
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Symbols.close,
                color: Theme.of(context).brightness == Brightness.light
                    ? AppTheme.chocolateBrown
                    : Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPandaChefSuccess() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        child: AspectRatio(
          aspectRatio: 1.0,
          child: Stack(
            children: [
              // Background Gradient
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.mandarinOrange.withOpacity(0.1),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              
              // Panda Chef Image
              Center(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    image: const DecorationImage(
                      image: NetworkImage(
                        'https://lh3.googleusercontent.com/aida-public/AB6AXuCdp-JY3KI_ZAz9kIsrphtDTg12d0N5UOxgy98zWFvbqS9xjiYdSK5-o0cSBzQXLThGU-l068yjevIf8aA7N04wZ3vm8I0eqb-_x7X2iyya2Hml_zcIxVzN03iJBbT6ma8OfFjIIOw1e0arNILVUuyP5mqZR4A0ZAMSDPgYNbxr60i-Qlqfp4E27X1C4XQX41XjhEOiQATYhxEKtoBbmr5Y-wl-BFMRjyyUIBDdVITm7ki_QMFvaI2ByS5nELlYJRJgZfvrLGTSxeI',
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              
              // Success Badge
              Positioned(
                top: MediaQuery.of(context).size.height * 0.2,
                right: MediaQuery.of(context).size.width * 0.1,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.light
                        ? Colors.white
                        : const Color(0xFF221810),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.basilGreen,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: AppTheme.basilGreen,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Symbols.check,
                          color: Colors.white,
                          size: 16,
                          weight: 700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Ready!',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppTheme.basilGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Floating List Accent
              Positioned(
                bottom: MediaQuery.of(context).size.height * 0.15,
                left: MediaQuery.of(context).size.width * 0.05,
                child: Transform.rotate(
                  angle: -3 * 3.14159 / 180,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.light
                          ? Colors.white
                          : const Color(0xFF221810),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.black.withOpacity(0.05),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 48,
                          height: 6,
                          decoration: BoxDecoration(
                            color: AppTheme.mandarinOrange.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 40,
                          height: 6,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 56,
                          height: 6,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeadline() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(
        'Your recipe is ready.\nLet\'s cook!',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: Theme.of(context).brightness == Brightness.light
              ? AppTheme.chocolateBrown
              : Colors.white,
          height: 1.2,
        ),
      ),
    );
  }

  Widget _buildDescription() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Text(
        'Everything is organized and ready for your first kitchen adventure with AI precision.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: Theme.of(context).brightness == Brightness.light
              ? AppTheme.chocolateBrown.withOpacity(0.7)
              : Colors.white.withOpacity(0.7),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildFooterActions() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Page Indicators
          Row(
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
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: AppTheme.mandarinOrange.withOpacity(0.2),
                ),
              ),
              Container(
                width: 20,
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: AppTheme.mandarinOrange,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Primary Action Button
          ElevatedButton(
            onPressed: () async {
              final authService = AuthService();
              // Mark onboarding as completed
              await authService.completeOnboarding();
              // Mark that app has been launched (no longer first time)
              await authService.markAppLaunched();
              if (!context.mounted) return;
              
              // Check if user is logged in
              final isLoggedIn = await authService.isLoggedIn();
              if (isLoggedIn) {
                context.go('/ai-recipe-finder');
              } else {
                context.go('/auth/login');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.mandarinOrange,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 60),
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
                  Symbols.chef_hat,
                  color: Colors.white,
                  size: 20,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Home Indicator
          Container(
            width: 128,
            height: 4,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              color: Theme.of(context).brightness == Brightness.light
                  ? AppTheme.chocolateBrown.withOpacity(0.1)
                  : Colors.white.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }
}
