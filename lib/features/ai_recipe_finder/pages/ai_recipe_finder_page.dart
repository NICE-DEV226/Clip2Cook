import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_theme.dart';
import '../../../data/providers/recipe_provider.dart';
import '../../../data/providers/user_provider.dart';
import '../widgets/trending_recipe_card.dart';
import '../widgets/upload_section.dart';

class AiRecipeFinderPage extends StatefulWidget {
  const AiRecipeFinderPage({super.key});

  @override
  State<AiRecipeFinderPage> createState() => _AiRecipeFinderPageState();
}

class _AiRecipeFinderPageState extends State<AiRecipeFinderPage> {
  final TextEditingController _linkController = TextEditingController();

  @override
  void dispose() {
    _linkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),
            
            // Main Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    
                    // Title Section
                    _buildTitleSection(),
                    
                    const SizedBox(height: 32),
                    
                    // Upload Section
                    UploadSection(
                      onVideoSelected: () => _handleVideoUpload(),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Link Input Section
                    _buildLinkInputSection(),
                    
                    const SizedBox(height: 32),
                    
                    // Trending Section
                    _buildTrendingSection(),
                    
                    const SizedBox(height: 100), // Bottom padding for navigation
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final user = context.watch<UserProvider>().user;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.offWhite.withOpacity(0.8),
        border: Border(
          bottom: BorderSide(
            color: AppTheme.chocolateBrown.withOpacity(0.05),
          ),
        ),
      ),
      child: Row(
        children: [
          // Profile Avatar
          GestureDetector(
            onTap: () => context.push('/user-profile'),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.basilGreen.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: ClipOval(
                child: Image.network(
                  user.avatarUrl,
                  width: 34,
                  height: 34,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppTheme.basilGreen.withOpacity(0.1),
                      child: Icon(
                        Symbols.person,
                        color: AppTheme.basilGreen,
                        size: 20,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          
          // Title
          Expanded(
            child: Center(
              child: Text(
                'AI Recipe Finder',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          
          // Settings Button (Removed)
          const SizedBox(width: 48), // Spacer to balance title if needed, or just remove
        ],
      ),
    );
  }

  Widget _buildTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Find Your Next Meal',
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.chocolateBrown,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Extract recipes from your favorite creators instantly.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.chocolateBrownLight,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildLinkInputSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Or paste a video link',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.chocolateBrown,
          ),
        ),
        const SizedBox(height: 12),
        
        // Link Input Field
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.chocolateBrown.withOpacity(0.1),
            ),
          ),
          child: TextField(
            controller: _linkController,
            decoration: InputDecoration(
              hintText: 'YouTube, TikTok, or Instagram URL',
              hintStyle: TextStyle(
                color: AppTheme.chocolateBrownLight.withOpacity(0.4),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
              suffixIcon: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Icon(
                  Symbols.link,
                  color: AppTheme.chocolateBrownLight,
                ),
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Analyze Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _handleLinkAnalysis,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.mandarinOrange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
              shadowColor: AppTheme.mandarinOrange.withOpacity(0.25),
            ),
            child: Text(
              'Analyze from Link',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTrendingSection() {
    return Consumer<RecipeProvider>(
      builder: (context, recipeProvider, child) {
        final trendingRecipes = recipeProvider.trendingRecipes;
        
        return Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Trending Now',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.chocolateBrown,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/recipe-library'),
                  child: Text(
                    'See all',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.basilGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Trending Recipes List
            ...trendingRecipes.map((recipe) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TrendingRecipeCard(
                recipe: recipe,
                onTap: () => context.push('/recipe-details/${recipe.id}'),
              ),
            )),
          ],
        );
      },
    );
  }

  void _handleVideoUpload() {
    // Navigate to AI processing page
    context.go('/ai-processing');
  }

  void _handleLinkAnalysis() {
    if (_linkController.text.isNotEmpty) {
      // Navigate to AI processing page
      context.go('/ai-processing');
    }
  }
}
