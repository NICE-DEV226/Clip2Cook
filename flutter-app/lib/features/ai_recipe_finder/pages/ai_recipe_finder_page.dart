import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/gradient_scaffold.dart';
import '../../../app/widgets/glass_card.dart';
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

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 32),
                    
                    // Hero Section
                    _buildHero(),
                    
                    const SizedBox(height: 48),
                    
                    // Main Interaction: Upload
                    Text(
                      'AI KITCHEN',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.3),
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    UploadSection(
                      onVideoSelected: (path) => context.push('/ai-processing', extra: {'videoPath': path}),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Interaction: Link Input
                    _buildLinkInput(),
                    
                    const SizedBox(height: 56),

                    // Favorites Section
                    _buildFavoritesSection(),
                    
                    const SizedBox(height: 48),
                    
                    // Discover Section
                    _buildDiscoverSection(),
                    
                    const SizedBox(height: 64),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFavoritesSection() {
    return Consumer<RecipeProvider>(
      builder: (context, provider, _) {
        final favorites = provider.favoriteRecipes;
        if (favorites.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Your Favorites',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/recipe-library'),
                  child: const Text('View All', style: TextStyle(color: AppTheme.mandarinOrange, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: favorites.length,
                separatorBuilder: (context, index) => const SizedBox(width: 16),
                itemBuilder: (context, index) {
                  final recipe = favorites[index];
                  return SizedBox(
                    width: 280,
                    child: GlassCard(
                      padding: EdgeInsets.zero,
                      borderRadius: 24,
                      child: TrendingRecipeCard(
                        recipe: recipe,
                        onTap: () => context.push('/recipe-details/${recipe.id}'),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader() {
    final user = context.watch<UserProvider>().user;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => context.push('/user-profile'),
                child: Hero(
                  tag: 'user-avatar',
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.mandarinOrange.withOpacity(0.5), width: 1.5),
                    ),
                    child: CircleAvatar(
                      backgroundImage: NetworkImage(user.avatarUrl),
                      radius: 20,
                      backgroundColor: Colors.white10,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Image.asset(
                'assets/images/logo.png',
                height: 24,
                errorBuilder: (context, error, stackTrace) => const Text(
                  'CLIP2COOK',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.mandarinOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.mandarinOrange.withOpacity(0.2)),
            ),
            child: const Row(
              children: [
                Icon(Icons.stars_rounded, color: AppTheme.mandarinOrange, size: 14),
                SizedBox(width: 6),
                Text(
                  'PREMIUM',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 10,
                    color: AppTheme.mandarinOrange,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero() {
    final user = context.watch<UserProvider>().user;
    final userName = user.name.split(' ').first;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${_getGreeting()}, $userName 👋',
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Ready to create\nsomething delicious?',
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            height: 1.1,
            fontSize: 34,
            letterSpacing: -1,
          ),
        ),
      ],
    );
  }

  Widget _buildLinkInput() {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      borderRadius: 20,
      baseColor: Colors.white.withOpacity(0.05),
      child: Row(
        children: [
          Icon(Icons.link_rounded, color: Colors.white.withOpacity(0.3), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _linkController,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Paste a video link...',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            onPressed: _handleLinkAnalysis,
            icon: const Icon(Icons.auto_awesome_rounded, color: AppTheme.mandarinOrange, size: 22),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildDiscoverSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Trending Recipes',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 20),
        Consumer<RecipeProvider>(
          builder: (context, provider, _) {
            final recipes = provider.trendingRecipes.take(3).toList();
            if (recipes.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    'No trending recipes found.',
                    style: TextStyle(color: Colors.white.withOpacity(0.3)),
                  ),
                ),
              );
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recipes.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final recipe = recipes[index];
                return GlassCard(
                  padding: EdgeInsets.zero,
                  borderRadius: 24,
                  child: TrendingRecipeCard(
                    recipe: recipe,
                    onTap: () => context.push('/recipe-details/${recipe.id}'),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  void _handleLinkAnalysis() {
    if (_linkController.text.isNotEmpty) {
      context.push('/ai-processing', extra: _linkController.text);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please paste a recipe link first.')),
      );
    }
  }
}
