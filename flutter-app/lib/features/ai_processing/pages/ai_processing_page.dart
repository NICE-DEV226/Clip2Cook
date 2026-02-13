import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/gradient_scaffold.dart';
import '../../../app/widgets/glass_card.dart';
import '../../../services/clip2cook_api.dart';
import '../../../services/auth_service.dart';

enum ProcessingStage {
  initial,      // 25% - Video capture
  ingredients,  // 50% - Ingredient analysis
  techniques,   // 75% - Technique analysis
  finalizing,   // 95% - Recipe generation
  complete,     // 100% - Done
  error         // New: Error state
}

class ProcessLog {
  final String title;
  final String subtitle;
  final bool isComplete;
  final bool isActive;
  final bool isError;

  ProcessLog({
    required this.title,
    required this.subtitle,
    this.isComplete = false,
    this.isActive = false,
    this.isError = false,
  });
}

class AiProcessingPage extends StatefulWidget {
  final String? videoUrl;
  final String? videoPath;

  const AiProcessingPage({super.key, this.videoUrl, this.videoPath});

  @override
  State<AiProcessingPage> createState() => _AiProcessingPageState();
}

class _AiProcessingPageState extends State<AiProcessingPage> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  ProcessingStage _currentStage = ProcessingStage.initial;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    
    _startActualAnalysis();
  }
  
  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _startActualAnalysis() async {
    final isUrl = widget.videoUrl != null && widget.videoUrl!.isNotEmpty;
    final isPath = widget.videoPath != null && widget.videoPath!.isNotEmpty;

    if (!isUrl && !isPath) {
      _handleError('No video URL or file provided');
      return;
    }

    try {
      // Stage 1: Initial (Started)
      if (mounted) setState(() => _currentStage = ProcessingStage.initial);

      // Start simulation (will check for error state)
      _simulateProgressSteps();

      // Call API
      AnalysisResult result;
      final token = await AuthService().getToken();

      if (isUrl) {
        result = await Clip2CookApi.analyzeVideo(
          videoUrl: widget.videoUrl!,
          language: 'en',
          authToken: token,
        );
      } else {
        result = await Clip2CookApi.uploadVideo(
          filePath: widget.videoPath!,
          language: 'en',
          authToken: token,
        );
      }

      // If we are in error state (e.g. simulation failed? unlikely), stop.
      if (_currentStage == ProcessingStage.error) return;

      // Stage 4: Finalizing
      if (mounted) setState(() => _currentStage = ProcessingStage.finalizing);
      await Future.delayed(const Duration(seconds: 1)); 

      // Stage 5: Complete
      if (mounted) setState(() => _currentStage = ProcessingStage.complete);
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        context.go('/recipe-result', extra: result.recipe);
      }

    } catch (e) {
      _handleError(e.toString());
    }
  }

  void _simulateProgressSteps() async {
    // Stage 2: Ingredients (after ~5s)
    await Future.delayed(const Duration(seconds: 5));
    if (_currentStage == ProcessingStage.error) return;
    if (mounted) setState(() => _currentStage = ProcessingStage.ingredients);

    // Stage 3: Techniques (after ~5s)
    await Future.delayed(const Duration(seconds: 5));
    if (_currentStage == ProcessingStage.error) return;
    if (mounted) setState(() => _currentStage = ProcessingStage.techniques);
  }

  void _handleError(String message) {
    if (mounted) {
      setState(() {
        _currentStage = ProcessingStage.error;
        _errorMessage = message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isError = _currentStage == ProcessingStage.error;

    return GradientScaffold(
      body: Column(
        children: [
          _buildTopBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 32),
                  _buildMascot(),
                  const SizedBox(height: 48),
                  
                  if (isError)
                    _buildErrorContent()
                  else ...[
                    _buildStatusText(),
                    const SizedBox(height: 48),
                    _buildProgressTracker(),
                    const SizedBox(height: 48),
                    GlassCard(
                      child: _buildDetailedProgress(),
                    ),
                    const SizedBox(height: 32),
                    GlassCard(
                      child: _buildProcessLogs(),
                    ),
                  ],
                  
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
          if (!isError) _buildCancelButton(),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.go('/ai-recipe-finder'),
            icon: Icon(
              Icons.arrow_back_ios_new,
              color: Theme.of(context).brightness == Brightness.light
                  ? AppTheme.chocolateBrown
                  : Colors.white,
            ),
          ),
          Expanded(
            child: Text(
              _currentStage == ProcessingStage.error ? 'Analysis Failed' : 'AI Processing',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
                color: Theme.of(context).brightness == Brightness.light
                    ? AppTheme.chocolateBrown
                    : Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 48), // Balance back button
        ],
      ),
    );
  }

  Widget _buildErrorContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Text(
            'Something went wrong',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _errorMessage ?? 'Unknown error occurred',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).brightness == Brightness.light
                  ? AppTheme.chocolateBrown
                  : Colors.white70,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () => context.go('/ai-recipe-finder'),
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.mandarinOrange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMascot() {
    final isError = _currentStage == ProcessingStage.error;
    final config = _getStageConfig();
    
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!isError)
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Container(
                  width: 200 + (_pulseController.value * 20),
                  height: 200 + (_pulseController.value * 20),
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
          Container(
            width: 200,
            height: 200,
             decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: isError ? Colors.red.withOpacity(0.3) : AppTheme.mandarinOrange.withOpacity(0.2),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
              image: DecorationImage(
                image: NetworkImage(isError 
                  ? 'https://cdn-icons-png.flaticon.com/512/755/755014.png' // Error icon replacement
                  : config['mascotUrl']),
                fit: BoxFit.cover,
                colorFilter: isError 
                    ? const ColorFilter.mode(Colors.red, BlendMode.color) 
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusText() {
    final config = _getStageConfig();
    return Column(
      children: [
        Text(
          config['title'],
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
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
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).brightness == Brightness.light
                ? AppTheme.chocolateBrown.withOpacity(0.6)
                : Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressTracker() {
    final config = _getStageConfig();
    final activeStep = config['activeStep'] as int;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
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
    );
  }

  Widget _buildStep(IconData icon, int stepIndex, int activeStep) {
    final isComplete = stepIndex < activeStep;
    final isActive = stepIndex == activeStep;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isComplete || isActive ? AppTheme.mandarinOrange : Colors.transparent,
        border: Border.all(
          color: isComplete || isActive ? AppTheme.mandarinOrange : Colors.grey.withOpacity(0.5),
          width: 2,
        ),
        boxShadow: isActive ? [
          BoxShadow(
             color: AppTheme.mandarinOrange.withOpacity(0.4),
             blurRadius: 10,
             spreadRadius: 2,
          )
        ] : null,
      ),
      child: Icon(
        icon,
        color: isComplete || isActive ? Colors.white : Colors.grey,
        size: 20,
      ),
    );
  }

  Widget _buildConnector(int stepIndex, int activeStep) {
    final isComplete = stepIndex < activeStep;
    return Expanded(
      child: Container(
        height: 2,
        color: isComplete ? AppTheme.mandarinOrange : Colors.grey.withOpacity(0.3),
      ),
    );
  }

  Widget _buildDetailedProgress() {
    final config = _getStageConfig();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(config['stageLabel'], style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(config['progressText'], style: const TextStyle(
              fontWeight: FontWeight.bold, 
              color: AppTheme.mandarinOrange,
              fontSize: 18
            )),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: config['progress'],
            minHeight: 10,
            backgroundColor: Colors.grey.withOpacity(0.2),
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.mandarinOrange),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          config['stageSubtext'],
          style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
        ),
      ],
    );
  }

  Widget _buildProcessLogs() {
    final logs = _getProcessLogs();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('PROCESS LOGS', style: TextStyle(
          fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2
        )),
        const SizedBox(height: 16),
        ...logs.map((log) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Icon(
                log.isComplete ? Icons.check_circle : (log.isActive ? Icons.sync : Icons.circle_outlined),
                size: 16,
                color: log.isComplete ? Colors.green : (log.isActive ? AppTheme.mandarinOrange : Colors.grey),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(log.title, style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: log.isActive ? AppTheme.mandarinOrange : null
                    )),
                    Text(log.subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              )
            ],
          ),
        )),
      ],
    );
  }

  Widget _buildCancelButton() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: TextButton(
        onPressed: () => context.go('/ai-recipe-finder'),
        child: Text(
          'Cancel Analysis',
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.light
                ? Colors.grey[600]
                : Colors.grey[400],
          ),
        ),
      ),
    );
  }

  // Configurations
  Map<String, dynamic> _getStageConfig() {
     // Default config for error state to avoid null errors
    if (_currentStage == ProcessingStage.error) {
       return {
          'title': 'Analysis Failed',
          'subtitle': 'An error occurred',
          'mascotUrl': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDO--GwqSRelQ-0h1BiCxVHS7nfUX-jdt3mlPUHQ-BhVQt1KBlMxK09Zi2gxNEiBXJlNMjxWJW0CUs75L4IhEB-EKjfQr4ve2ZLEVjhB4sgFKGp_0QzkwRa28RuP_-xSmOIaclT9jKni-T0fqaid-j6AUYapXFZ3vOX8Xq18JEmwH6BaOaVUCldKfv6kC1u0nBwKXBSOJR27_H-emdP9C9spbQwTB2PiiMIDXO7Hf6z71n_ZMbiFZBVzWaTgKhzLPcBshXrZTjmOt8',
          'progress': 0.0,
          'progressText': 'Error',
          'activeStep': 0,
          'stageLabel': 'Error',
          'stageSubtext': 'Failed',
        };
    }

    switch (_currentStage) {
      case ProcessingStage.initial:
        return {
          'title': 'Analyzing video...',
          'subtitle': 'Extracting visual data',
          'mascotUrl': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDO--GwqSRelQ-0h1BiCxVHS7nfUX-jdt3mlPUHQ-BhVQt1KBlMxK09Zi2gxNEiBXJlNMjxWJW0CUs75L4IhEB-EKjfQr4ve2ZLEVjhB4sgFKGp_0QzkwRa28RuP_-xSmOIaclT9jKni-T0fqaid-j6AUYapXFZ3vOX8Xq18JEmwH6BaOaVUCldKfv6kC1u0nBwKXBSOJR27_H-emdP9C9spbQwTB2PiiMIDXO7Hf6z71n_ZMbiFZBVzWaTgKhzLPcBshXrZTjmOt8',
          'progress': 0.25,
          'progressText': '25%',
          'activeStep': 0,
          'stageLabel': 'Stage 1 of 4',
          'stageSubtext': 'Extracting video frames...',
        };
      case ProcessingStage.ingredients:
        return {
          'title': 'Identifying ingredients...',
          'subtitle': 'Detecting food items',
          'mascotUrl': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDO--GwqSRelQ-0h1BiCxVHS7nfUX-jdt3mlPUHQ-BhVQt1KBlMxK09Zi2gxNEiBXJlNMjxWJW0CUs75L4IhEB-EKjfQr4ve2ZLEVjhB4sgFKGp_0QzkwRa28RuP_-xSmOIaclT9jKni-T0fqaid-j6AUYapXFZ3vOX8Xq18JEmwH6BaOaVUCldKfv6kC1u0nBwKXBSOJR27_H-emdP9C9spbQwTB2PiiMIDXO7Hf6z71n_ZMbiFZBVzWaTgKhzLPcBshXrZTjmOt8',
          'progress': 0.50,
          'progressText': '50%',
          'activeStep': 1,
          'stageLabel': 'Stage 2 of 4',
          'stageSubtext': 'Recognizing ingredients...',
        };
      case ProcessingStage.techniques:
        return {
          'title': 'Analyzing techniques...',
          'subtitle': 'Understanding cooking methods',
          'mascotUrl': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDO--GwqSRelQ-0h1BiCxVHS7nfUX-jdt3mlPUHQ-BhVQt1KBlMxK09Zi2gxNEiBXJlNMjxWJW0CUs75L4IhEB-EKjfQr4ve2ZLEVjhB4sgFKGp_0QzkwRa28RuP_-xSmOIaclT9jKni-T0fqaid-j6AUYapXFZ3vOX8Xq18JEmwH6BaOaVUCldKfv6kC1u0nBwKXBSOJR27_H-emdP9C9spbQwTB2PiiMIDXO7Hf6z71n_ZMbiFZBVzWaTgKhzLPcBshXrZTjmOt8',
          'progress': 0.75,
          'progressText': '75%',
          'activeStep': 2,
          'stageLabel': 'Stage 3 of 4',
          'stageSubtext': 'Detecting actions...',
        };
      case ProcessingStage.finalizing:
      case ProcessingStage.complete:
        return {
          'title': 'Finalizing recipe...',
          'subtitle': 'Writing instructions',
          'mascotUrl': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDO--GwqSRelQ-0h1BiCxVHS7nfUX-jdt3mlPUHQ-BhVQt1KBlMxK09Zi2gxNEiBXJlNMjxWJW0CUs75L4IhEB-EKjfQr4ve2ZLEVjhB4sgFKGp_0QzkwRa28RuP_-xSmOIaclT9jKni-T0fqaid-j6AUYapXFZ3vOX8Xq18JEmwH6BaOaVUCldKfv6kC1u0nBwKXBSOJR27_H-emdP9C9spbQwTB2PiiMIDXO7Hf6z71n_ZMbiFZBVzWaTgKhzLPcBshXrZTjmOt8',
          'progress': 0.95,
          'progressText': '95%',
          'activeStep': 3,
          'stageLabel': 'Stage 4 of 4',
          'stageSubtext': 'Generating output...',
        };
      default:
        return {};
    }
  }

  List<ProcessLog> _getProcessLogs() {
    if (_currentStage == ProcessingStage.error) return [];
    
    // Logic similar to before, simplified for brevity in this rewrite
    return [
       ProcessLog(title: 'Video Analysis', subtitle: 'Extracting frames', isComplete: _currentStage.index > 0, isActive: _currentStage.index == 0),
       ProcessLog(title: 'Ingredient Detection', subtitle: 'Identified key items', isComplete: _currentStage.index > 1, isActive: _currentStage.index == 1),
       ProcessLog(title: 'Technique Recognition', subtitle: 'Analyzing methods', isComplete: _currentStage.index > 2, isActive: _currentStage.index == 2),
       ProcessLog(title: 'Recipe Generation', subtitle: 'Formatting result', isComplete: _currentStage.index > 3, isActive: _currentStage.index >= 3),
    ];
  }
}
