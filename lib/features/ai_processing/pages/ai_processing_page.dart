import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../app/theme/app_theme.dart';

enum ProcessingStage {
  initial,      // 25% - Video capture
  ingredients,  // 50% - Ingredient analysis
  techniques,   // 75% - Technique analysis
  finalizing,   // 95% - Recipe generation
  complete      // 100% - Done
}

class ProcessLog {
  final String title;
  final String subtitle;
  final bool isComplete;
  final bool isActive;

  ProcessLog({
    required this.title,
    required this.subtitle,
    this.isComplete = false,
    this.isActive = false,
  });
}

class AiProcessingPage extends StatefulWidget {
  const AiProcessingPage({super.key});

  @override
  State<AiProcessingPage> createState() => _AiProcessingPageState();
}

class _AiProcessingPageState extends State<AiProcessingPage> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  ProcessingStage _currentStage = ProcessingStage.initial;
  Timer? _progressTimer;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    
    // Auto-progress through stages
    _startProcessing();
  }

  void _startProcessing() {
    _progressTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_currentStage == ProcessingStage.complete) {
        timer.cancel();
        // Navigate to recipe result
        context.go('/recipe-result');
      } else {
        setState(() {
          final currentIndex = ProcessingStage.values.indexOf(_currentStage);
          _currentStage = ProcessingStage.values[currentIndex + 1];
        });
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _progressTimer?.cancel();
    super.dispose();
  }

  // Get stage-specific configuration
  Map<String, dynamic> get _stageConfig {
    switch (_currentStage) {
      case ProcessingStage.initial:
        return {
          'title': 'Analyzing your cooking video...',
          'subtitle': 'Stage 1: Video Processing',
          'mascotUrl': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDO--GwqSRelQ-0h1BiCxVHS7nfUX-jdt3mlPUHQ-BhVQt1KBlMxK09Zi2gxNEiBXJlNMjxWJW0CUs75L4IhEB-EKjfQr4ve2ZLEVjhB4sgFKGp_0QzkwRa28RuP_-xSmOIaclT9jKni-T0fqaid-j6AUYapXFZ3vOX8Xq18JEmwH6BaOaVUCldKfv6kC1u0nBwKXBSOJR27_H-emdP9C9spbQwTB2PiiMIDXO7Hf6z71n_ZMbiFZBVzWaTgKhzLPcBshXrZTjmOt8',
          'mascotDecorations': <Widget>[],
          'progress': 0.25,
          'progressText': '25%',
          'activeStep': 0,
          'stageLabel': 'Stage 1 of 4',
          'stageSubtext': 'Extracting video frames...',
        };
      case ProcessingStage.ingredients:
        return {
          'title': 'Identifying ingredients...',
          'subtitle': 'Stage 2: Ingredient Analysis',
          'mascotUrl': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDO--GwqSRelQ-0h1BiCxVHS7nfUX-jdt3mlPUHQ-BhVQt1KBlMxK09Zi2gxNEiBXJlNMjxWJW0CUs75L4IhEB-EKjfQr4ve2ZLEVjhB4sgFKGp_0QzkwRa28RuP_-xSmOIaclT9jKni-T0fqaid-j6AUYapXFZ3vOX8Xq18JEmwH6BaOaVUCldKfv6kC1u0nBwKXBSOJR27_H-emdP9C9spbQwTB2PiiMIDXO7Hf6z71n_ZMbiFZBVzWaTgKhzLPcBshXrZTjmOt8',
          'mascotDecorations': <Widget>[],
          'progress': 0.50,
          'progressText': '50%',
          'activeStep': 1,
          'stageLabel': 'Stage 2 of 4',
          'stageSubtext': 'Recognizing ingredients...',
        };
      case ProcessingStage.techniques:
        return {
          'title': 'Identifying cooking techniques...',
          'subtitle': 'Stage 3: Technique Analysis',
          'mascotUrl': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDO--GwqSRelQ-0h1BiCxVHS7nfUX-jdt3mlPUHQ-BhVQt1KBlMxK09Zi2gxNEiBXJlNMjxWJW0CUs75L4IhEB-EKjfQr4ve2ZLEVjhB4sgFKGp_0QzkwRa28RuP_-xSmOIaclT9jKni-T0fqaid-j6AUYapXFZ3vOX8Xq18JEmwH6BaOaVUCldKfv6kC1u0nBwKXBSOJR27_H-emdP9C9spbQwTB2PiiMIDXO7Hf6z71n_ZMbiFZBVzWaTgKhzLPcBshXrZTjmOt8',
          'mascotDecorations': <Widget>[
            Positioned(
              bottom: 48,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Symbols.mode_fan, color: AppTheme.mandarinOrange, size: 20, fill: 1),
                  const SizedBox(width: 4),
                  Icon(Symbols.local_fire_department, color: AppTheme.mandarinOrange, size: 24, fill: 1),
                  const SizedBox(width: 4),
                  Icon(Symbols.mode_fan, color: AppTheme.mandarinOrange, size: 20, fill: 1),
                ],
              ),
            ),
          ],
          'progress': 0.75,
          'progressText': '75%',
          'activeStep': 2,
          'stageLabel': 'Stage 3 of 4',
          'stageSubtext': 'Detecting heat levels and motion...',
        };
      case ProcessingStage.finalizing:
        return {
          'title': 'Finalizing your recipe...',
          'subtitle': 'Structuring steps and shopping list',
          'mascotUrl': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDO--GwqSRelQ-0h1BiCxVHS7nfUX-jdt3mlPUHQ-BhVQt1KBlMxK09Zi2gxNEiBXJlNMjxWJW0CUs75L4IhEB-EKjfQr4ve2ZLEVjhB4sgFKGp_0QzkwRa28RuP_-xSmOIaclT9jKni-T0fqaid-j6AUYapXFZ3vOX8Xq18JEmwH6BaOaVUCldKfv6kC1u0nBwKXBSOJR27_H-emdP9C9spbQwTB2PiiMIDXO7Hf6z71n_ZMbiFZBVzWaTgKhzLPcBshXrZTjmOt8',
          'mascotDecorations': <Widget>[],
          'progress': 0.95,
          'progressText': '95%',
          'activeStep': 3,
          'stageLabel': 'Stage 4 of 4',
          'stageSubtext': 'Generating recipe output...',
        };
      case ProcessingStage.complete:
        return {
          'title': 'Recipe ready!',
          'subtitle': 'Redirecting...',
          'mascotUrl': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDO--GwqSRelQ-0h1BiCxVHS7nfUX-jdt3mlPUHQ-BhVQt1KBlMxK09Zi2gxNEiBXJlNMjxWJW0CUs75L4IhEB-EKjfQr4ve2ZLEVjhB4sgFKGp_0QzkwRa28RuP_-xSmOIaclT9jKni-T0fqaid-j6AUYapXFZ3vOX8Xq18JEmwH6BaOaVUCldKfv6kC1u0nBwKXBSOJR27_H-emdP9C9spbQwTB2PiiMIDXO7Hf6z71n_ZMbiFZBVzWaTgKhzLPcBshXrZTjmOt8',
          'mascotDecorations': <Widget>[],
          'progress': 1.0,
          'progressText': '100%',
          'activeStep': 3,
          'stageLabel': 'Complete',
          'stageSubtext': 'Recipe generated successfully!',
        };
    }
  }

  List<ProcessLog> get _processLogs {
    switch (_currentStage) {
      case ProcessingStage.initial:
        return [
          ProcessLog(
            title: 'Video Frame Analysis',
            subtitle: 'High resolution frames extracted (60fps)',
            isActive: true,
          ),
          ProcessLog(
            title: 'Ingredient Recognition',
            subtitle: 'Waiting for frame analysis...',
          ),
          ProcessLog(
            title: 'Technique Analysis',
            subtitle: 'Waiting for ingredient data...',
          ),
          ProcessLog(
            title: 'Recipe Generation',
            subtitle: 'Waiting for technique analysis...',
          ),
        ];
      case ProcessingStage.ingredients:
        return [
          ProcessLog(
            title: 'Video Frame Analysis',
            subtitle: 'High resolution frames extracted (60fps)',
            isComplete: true,
          ),
          ProcessLog(
            title: 'Ingredient Recognition',
            subtitle: 'Onion, Garlic, Olive Oil identified',
            isActive: true,
          ),
          ProcessLog(
            title: 'Technique Analysis',
            subtitle: 'Waiting for ingredient data...',
          ),
          ProcessLog(
            title: 'Recipe Generation',
            subtitle: 'Waiting for technique analysis...',
          ),
        ];
      case ProcessingStage.techniques:
        return [
          ProcessLog(
            title: 'Video Frame Analysis',
            subtitle: 'High resolution frames extracted (60fps)',
            isComplete: true,
          ),
          ProcessLog(
            title: 'Ingredient Recognition',
            subtitle: 'Onion, Garlic, Olive Oil identified',
            isComplete: true,
          ),
          ProcessLog(
            title: 'Technique Analysis',
            subtitle: 'Analyzing chopping and sautéing patterns...',
            isActive: true,
          ),
          ProcessLog(
            title: 'Recipe Generation',
            subtitle: 'Waiting for technique analysis...',
          ),
        ];
      case ProcessingStage.finalizing:
      case ProcessingStage.complete:
        return [
          ProcessLog(
            title: 'Video Frame Analysis',
            subtitle: 'High resolution frames analyzed',
            isComplete: true,
          ),
          ProcessLog(
            title: 'Ingredient Extraction',
            subtitle: 'Quantities and items identified',
            isComplete: true,
          ),
          ProcessLog(
            title: 'Technique Mapping',
            subtitle: 'Cooking methods verified',
            isComplete: true,
          ),
          ProcessLog(
            title: 'Recipe Generation',
            subtitle: _currentStage == ProcessingStage.complete 
                ? 'Recipe generated successfully!' 
                : 'Structuring steps and shopping list...',
            isActive: _currentStage == ProcessingStage.finalizing,
            isComplete: _currentStage == ProcessingStage.complete,
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = _stageConfig;
    
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? AppTheme.offWhite
          : const Color(0xFF221810),
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            _buildTopBar(),
            
            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 32),
                    
                    // Mascot with Pulse Effect
                    _buildMascot(config),
                    
                    const SizedBox(height: 48),
                    
                    // Status Text
                    _buildStatusText(config),
                    
                    const SizedBox(height: 48),
                    
                    // Progress Tracker
                    _buildProgressTracker(config),
                    
                    const SizedBox(height: 48),
                    
                    // Detailed Progress
                    _buildDetailedProgress(config),
                    
                    const SizedBox(height: 32),
                    
                    // Process Logs
                    _buildProcessLogs(),
                    
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
            
            // Cancel Button
            _buildCancelButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              _progressTimer?.cancel();
              context.go('/ai-recipe-finder');
            },
            child: Icon(
              Icons.arrow_back_ios,
              color: Theme.of(context).brightness == Brightness.light
                  ? AppTheme.chocolateBrown
                  : Colors.white,
              size: 24,
            ),
          ),
          Expanded(
            child: Text(
              'AI Analysis',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).brightness == Brightness.light
                    ? AppTheme.chocolateBrown
                    : Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 24),
        ],
      ),
    );
  }

  Widget _buildMascot(Map<String, dynamic> config) {
    return SizedBox(
      width: 256,
      height: 256,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulse ring animation
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Container(
                width: 256 + (_pulseController.value * 20),
                height: 256 + (_pulseController.value * 20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.mandarinOrange.withOpacity(0.3 - (_pulseController.value * 0.3)),
                    width: 4,
                  ),
                ),
              );
            },
          ),
          
          // Background circle
          Container(
            width: 256,
            height: 256,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.white.withOpacity(0.5)
                  : Colors.white.withOpacity(0.05),
              border: Border.all(
                color: AppTheme.mandarinOrange.withOpacity(0.1),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
          ),
          
          // Mascot image
          Container(
            width: 256,
            height: 256,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                image: NetworkImage(config['mascotUrl']),
                fit: BoxFit.cover,
              ),
            ),
          ),
          
          // Stage-specific decorations (e.g., fire icons for technique stage)
          ...config['mascotDecorations'] as List<Widget>,
        ],
      ),
    );
  }

  Widget _buildStatusText(Map<String, dynamic> config) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Text(
            config['title'],
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).brightness == Brightness.light
                  ? AppTheme.chocolateBrown
                  : Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            config['subtitle'],
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).brightness == Brightness.light
                  ? AppTheme.chocolateBrown.withOpacity(0.6)
                  : Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressTracker(Map<String, dynamic> config) {
    final activeStep = config['activeStep'] as int;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          // Step indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStep(Symbols.videocam, 0, activeStep),
              _buildConnector(0, activeStep),
              _buildStep(Symbols.nutrition, 1, activeStep),
              _buildConnector(1, activeStep),
              _buildStep(Symbols.skillet, 2, activeStep),
              _buildConnector(2, activeStep),
              _buildStep(Symbols.restaurant, 3, activeStep),
            ],
          ),
          const SizedBox(height: 16),
          // Step labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStepLabel('Capture', 0, activeStep),
              _buildStepLabel('Ingredients', 1, activeStep),
              _buildStepLabel('Technique', 2, activeStep),
              _buildStepLabel('Final Dish', 3, activeStep),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStep(IconData icon, int stepIndex, int activeStep) {
    final isComplete = stepIndex < activeStep;
    final isActive = stepIndex == activeStep;
    
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isComplete || isActive
            ? AppTheme.mandarinOrange
            : (Theme.of(context).brightness == Brightness.light
                ? Colors.white
                : const Color(0xFF221810)),
        border: Border.all(
          color: isComplete || isActive
              ? AppTheme.mandarinOrange
              : AppTheme.mandarinOrange.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: AppTheme.mandarinOrange.withOpacity(0.4),
                  blurRadius: 12,
                  spreadRadius: 4,
                ),
              ]
            : isComplete
                ? [
                    BoxShadow(
                      color: AppTheme.mandarinOrange.withOpacity(0.2),
                      blurRadius: 8,
                    ),
                  ]
                : null,
      ),
      child: Stack(
        children: [
          Center(
            child: Icon(
              icon,
              color: isComplete || isActive
                  ? Colors.white
                  : AppTheme.mandarinOrange.withOpacity(0.4),
              fill: isComplete || isActive ? 1 : 0,
              size: 24,
            ),
          ),
          if (isActive)
            Positioned(
              top: 0,
              right: 0,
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
    );
  }

  Widget _buildConnector(int stepIndex, int activeStep) {
    final isComplete = stepIndex < activeStep;
    
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isComplete
                  ? AppTheme.mandarinOrange
                  : AppTheme.mandarinOrange.withOpacity(0.3),
              width: 2,
              style: BorderStyle.solid,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepLabel(String label, int stepIndex, int activeStep) {
    final isActive = stepIndex == activeStep;
    
    return SizedBox(
      width: 48,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: isActive
              ? AppTheme.mandarinOrange
              : (Theme.of(context).brightness == Brightness.light
                  ? AppTheme.chocolateBrown.withOpacity(0.4)
                  : Colors.white.withOpacity(0.4)),
          fontSize: 10,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildDetailedProgress(Map<String, dynamic> config) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.mandarinOrange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      config['stageLabel'],
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.mandarinOrange,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      config['stageSubtext'],
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).brightness == Brightness.light
                            ? AppTheme.chocolateBrown.withOpacity(0.6)
                            : Colors.white.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
                Text(
                  config['progressText'],
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).brightness == Brightness.light
                        ? AppTheme.chocolateBrown
                        : Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: config['progress'],
                minHeight: 8,
                backgroundColor: AppTheme.mandarinOrange.withOpacity(0.2),
                valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.mandarinOrange),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProcessLogs() {
    final logs = _processLogs;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PROCESS LOGS',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: Theme.of(context).brightness == Brightness.light
                  ? AppTheme.chocolateBrown.withOpacity(0.4)
                  : Colors.white.withOpacity(0.4),
            ),
          ),
          const SizedBox(height: 16),
          ...logs.asMap().entries.map((entry) {
            final index = entry.key;
            final log = entry.value;
            final isLast = index == logs.length - 1;
            
            return _buildLogItem(log, isLast);
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildLogItem(ProcessLog log, bool isLast) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(top: 8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: log.isComplete
                    ? Colors.green
                    : log.isActive
                        ? AppTheme.mandarinOrange
                        : (Theme.of(context).brightness == Brightness.light
                            ? AppTheme.chocolateBrown.withOpacity(0.2)
                            : Colors.white.withOpacity(0.2)),
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                margin: const EdgeInsets.only(top: 4),
                color: log.isComplete
                    ? Colors.green.withOpacity(0.2)
                    : (Theme.of(context).brightness == Brightness.light
                        ? AppTheme.chocolateBrown.withOpacity(0.1)
                        : Colors.white.withOpacity(0.1)),
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        log.title,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: log.isActive
                              ? AppTheme.mandarinOrange
                              : (Theme.of(context).brightness == Brightness.light
                                  ? AppTheme.chocolateBrown
                                  : Colors.white),
                        ),
                      ),
                    ),
                    if (log.isComplete)
                      Icon(
                        Symbols.check_circle,
                        color: Colors.green,
                        size: 18,
                        fill: 1,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  log.subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: log.isActive
                        ? (Theme.of(context).brightness == Brightness.light
                            ? AppTheme.chocolateBrown.withOpacity(0.8)
                            : Colors.white.withOpacity(0.8))
                        : (Theme.of(context).brightness == Brightness.light
                            ? AppTheme.chocolateBrown.withOpacity(0.5)
                            : Colors.white.withOpacity(0.5)),
                    fontStyle: log.isActive ? FontStyle.italic : FontStyle.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCancelButton() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Theme.of(context).brightness == Brightness.light
                ? AppTheme.offWhite.withOpacity(0)
                : const Color(0xFF221810).withOpacity(0),
            Theme.of(context).brightness == Brightness.light
                ? AppTheme.offWhite
                : const Color(0xFF221810),
          ],
        ),
      ),
      child: TextButton(
        onPressed: () {
          _progressTimer?.cancel();
          context.go('/ai-recipe-finder');
        },
        child: Text(
          'Cancel Analysis',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.light
                ? AppTheme.chocolateBrown.withOpacity(0.4)
                : Colors.white.withOpacity(0.4),
          ),
        ),
      ),
    );
  }
}
