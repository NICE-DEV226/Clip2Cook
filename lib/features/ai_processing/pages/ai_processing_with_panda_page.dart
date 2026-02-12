import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../app/theme/app_theme.dart';

class AiProcessingWithPandaPage extends StatefulWidget {
  const AiProcessingWithPandaPage({super.key});

  @override
  State<AiProcessingWithPandaPage> createState() => _AiProcessingWithPandaPageState();
}

class _AiProcessingWithPandaPageState extends State<AiProcessingWithPandaPage>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotateController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotateAnimation;
  
  int _currentStep = 2; // Currently on "Ingredients" step

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _rotateController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _rotateAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rotateController,
      curve: Curves.linear,
    ));
    
    _pulseController.repeat(reverse: true);
    _rotateController.repeat();
    
    // Auto-navigate after processing
    _autoNavigate();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  void _autoNavigate() {
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        context.go('/onboarding/recipe-ready');
      }
    });
  }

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
            
            // Main Content
            Expanded(
              child: Column(
                children: [
                  const SizedBox(height: 32),
                  
                  // Clip2Cook Illustration
                  _buildPandaChefIllustration(),
                  
                  // Status Text
                  _buildStatusText(),
                  
                  const SizedBox(height: 48),
                  
                  // Progress Tracker
                  _buildProgressTracker(),
                ],
              ),
            ),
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
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                Symbols.arrow_back_ios,
                color: Theme.of(context).brightness == Brightness.light
                    ? AppTheme.chocolateBrown
                    : Colors.white,
                size: 24,
              ),
            ),
          ),
          Text(
            'AI Analysis',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).brightness == Brightness.light
                  ? AppTheme.chocolateBrown
                  : Colors.white,
              letterSpacing: -0.015,
            ),
          ),
          const SizedBox(width: 48), // Spacer
        ],
      ),
    );
  }

  Widget _buildPandaChefIllustration() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            width: 256,
            height: 256,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppTheme.mandarinOrange.withOpacity(0.2),
                width: 4,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Clip2Cook Image
                Container(
                  width: 256,
                  height: 256,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: const DecorationImage(
                      image: NetworkImage(
                        'https://lh3.googleusercontent.com/aida-public/AB6AXuDO--GwqSRelQ-0h1BiCxVHS7nfUX-jdt3mlPUHQ-BhVQt1KBlMxK09Zi2gxNEiBXJlNMjxWJW0CUs75L4IhEB-EKjfQr4ve2ZLEVjhB4sgFKGp_0QzkwRa28RuP_-xSmOIaclT9jKni-T0fqaid-j6AUYapXFZ3vOX8Xq18JEmwH6BaOaVUCldKfv6kC1u0nBwKXBSOJR27_H-emdP9C9spbQwTB2PiiMIDXO7Hf6z71n_ZMbiFZBVzWaTgKhzLPcBshXrZTjmOt8',
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusText() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Text(
            'Analyzing video...',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).brightness == Brightness.light
                  ? const Color(0xFF432a18)
                  : Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Identifying ingredients and techniques',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: const Color(0xFF432a18).withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressTracker() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          // Progress Line Background
          SizedBox(
            height: 48,
            child: Stack(
              children: [
                // Dashed Lines
                Positioned.fill(
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppTheme.mandarinOrange,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppTheme.mandarinOrange.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppTheme.mandarinOrange.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Step Icons
                Positioned.fill(
                  child: Row(
                    children: [
                      // Step 1: Video Camera (Complete)
                      Expanded(
                        child: _buildStepIcon(
                          Symbols.videocam,
                          'videocam',
                          true,
                          false,
                        ),
                      ),
                      
                      // Step 2: Ingredients (Active)
                      Expanded(
                        child: _buildStepIcon(
                          Symbols.nutrition,
                          'nutrition',
                          true,
                          true,
                        ),
                      ),
                      
                      // Step 3: Technique (Pending)
                      Expanded(
                        child: _buildStepIcon(
                          Symbols.skillet,
                          'skillet',
                          false,
                          false,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepIcon(
    IconData iconData,
    String iconName,
    bool isCompleted,
    bool isActive,
  ) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // Main Circle
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted
                    ? AppTheme.mandarinOrange
                    : Theme.of(context).brightness == Brightness.light
                        ? Colors.white
                        : const Color(0xFF221810),
                border: Border.all(
                  color: isActive
                      ? AppTheme.mandarinOrange.withOpacity(0.3)
                      : AppTheme.mandarinOrange.withOpacity(0.3),
                  width: 2,
                ),
                boxShadow: [
                  if (isCompleted)
                    BoxShadow(
                      color: AppTheme.mandarinOrange.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  if (isActive)
                    BoxShadow(
                      color: AppTheme.mandarinOrange.withOpacity(0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                ],
              ),
              child: Icon(
                iconName == 'nutrition' ? Icons.restaurant : iconData,
                color: isCompleted
                    ? Colors.white
                    : isActive
                        ? Colors.white
                        : AppTheme.mandarinOrange.withOpacity(0.4),
                size: 20,
                weight: isActive ? 700 : 400,
              ),
            ),
            
            // Pulsing Indicator for Active Step
            if (isActive)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.mandarinOrange,
                    border: Border.all(
                      color: Theme.of(context).brightness == Brightness.light
                          ? AppTheme.offWhite
                          : const Color(0xFF221810),
                      width: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
        
        const SizedBox(height: 16),
      ],
    );
  }
}
