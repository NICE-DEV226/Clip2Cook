import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/gradient_scaffold.dart';
import '../../../app/widgets/glass_card.dart';
import '../../../data/models/recipe_model.dart';
import '../../../data/providers/recipe_provider.dart';
import '../widgets/recipe_grid_card.dart';
import '../widgets/category_chips.dart';
import '../widgets/search_bar.dart';
import '../widgets/filter_bottom_sheet.dart';

class RecipeLibraryPage extends StatefulWidget {
  const RecipeLibraryPage({super.key});

  @override
  State<RecipeLibraryPage> createState() => _RecipeLibraryPageState();
}

class _RecipeLibraryPageState extends State<RecipeLibraryPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  
  String? _selectedCuisine;
  String? _selectedDiet;
  String? _selectedType;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheet(
        initialCuisine: _selectedCuisine,
        initialDiet: _selectedDiet,
        initialType: _selectedType,
        onApply: (cuisine, diet, type) {
          setState(() {
            _selectedCuisine = cuisine;
            _selectedDiet = diet;
            _selectedType = type;
          });
          _performSearch();
        },
      ),
    );
  }

  void _performSearch() {
    final provider = Provider.of<RecipeProvider>(context, listen: false);
    final query = _searchController.text.trim();
    
    if (query.isEmpty && _selectedCuisine == null && _selectedDiet == null && _selectedType == null) {
      provider.resetToLocal();
      return;
    }

    provider.searchRecipes(
      query,
      cuisine: _selectedCuisine,
      diet: _selectedDiet,
      type: _selectedType,
    );
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _selectedCuisine = null;
      _selectedDiet = null;
      _selectedType = null;
    });
    Provider.of<RecipeProvider>(context, listen: false).resetToLocal();
  }

  @override
  Widget build(BuildContext context) {
    final recipeProvider = Provider.of<RecipeProvider>(context);
    final isOnline = recipeProvider.isOnlineSearch;

    return GradientScaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: CategoryChips(
                selectedCategory: _selectedCategory,
                onCategorySelected: (category) {
                  setState(() => _selectedCategory = category);
                  final provider = Provider.of<RecipeProvider>(context, listen: false);
                  final currentQuery = _searchController.text.trim();
                  
                  if (category == 'All') {
                    provider.searchRecipes(currentQuery);
                  } else {
                    provider.searchRecipes(currentQuery, type: category.toLowerCase());
                  }
                },
              ),
            ),
            
            if (isOnline) _buildActiveFilters(),

            Expanded(
              child: recipeProvider.isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppTheme.mandarinOrange))
                  : _buildRecipeContent(recipeProvider, isOnline),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'COLLECTION',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.3),
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 2,
                    ),
                  ),
                  const Text(
                    'Your Cookbook',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                    ),
                  ),
                ],
              ),
              _buildNotificationButton(),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  borderRadius: 16,
                  child: TextField(
                    controller: _searchController,
                    onSubmitted: (_) => _performSearch(),
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search your kitchen...',
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
                      icon: Icon(Icons.search, color: Colors.white.withOpacity(0.3)),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _showFilters,
                child: GlassCard(
                  padding: const EdgeInsets.all(12),
                  borderRadius: 16,
                  baseColor: (_selectedCuisine != null || _selectedDiet != null || _selectedType != null)
                      ? AppTheme.mandarinOrange.withOpacity(0.3)
                      : null,
                  child: Icon(
                    Icons.tune_rounded,
                    color: (_selectedCuisine != null || _selectedDiet != null || _selectedType != null)
                        ? AppTheme.mandarinOrange
                        : Colors.white.withOpacity(0.6),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationButton() {
    return GlassCard(
      borderRadius: 14,
      padding: const EdgeInsets.all(10),
      child: Stack(
        children: [
          Icon(Icons.notifications_none_rounded, color: Colors.white.withOpacity(0.8), size: 24),
          Positioned(
            right: 2,
            top: 2,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(color: AppTheme.mandarinOrange, shape: BoxShape.circle),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeContent(RecipeProvider provider, bool isOnline) {
    final recipes = provider.recipes;
    
    if (recipes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.restaurant_menu, size: 64, color: Colors.white.withOpacity(0.1)),
            const SizedBox(height: 16),
            Text(
              isOnline ? 'No matching recipes found online.' : 'Your library is empty.',
              style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 16),
            ),
            if (isOnline) ...[
              const SizedBox(height: 24),
              TextButton(
                onPressed: _clearSearch,
                child: const Text('Back to My Recipes', style: TextStyle(color: AppTheme.mandarinOrange)),
              ),
            ],
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.72,
      ),
      itemCount: recipes.length,
      itemBuilder: (context, index) {
        final recipe = recipes[index];
        return RecipeGridCard(
          recipe: recipe,
          onTap: () => context.push('/recipe-details/${recipe.id}'),
          onFavoriteToggle: () => provider.toggleFavorite(recipe),
        );
      },
    );
  }

  Widget _buildActiveFilters() {
    final filters = [
      if (_selectedCuisine != null) 'Cuisine: $_selectedCuisine',
      if (_selectedDiet != null) 'Diet: $_selectedDiet',
      if (_selectedType != null) 'Type: $_selectedType',
    ];

    if (filters.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 44,
      margin: const EdgeInsets.only(bottom: 16),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            borderRadius: 12,
            baseColor: AppTheme.mandarinOrange.withOpacity(0.1),
            child: Row(
              children: [
                Text(
                  filters[index].split(': ').last,
                  style: const TextStyle(color: AppTheme.mandarinOrange, fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      if (filters[index].startsWith('Cuisine')) _selectedCuisine = null;
                      if (filters[index].startsWith('Diet')) _selectedDiet = null;
                      if (filters[index].startsWith('Type')) _selectedType = null;
                    });
                    _performSearch();
                  },
                  child: const Icon(Icons.close, size: 14, color: AppTheme.mandarinOrange),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFAB() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16, right: 8),
      child: FloatingActionButton(
        onPressed: () => context.go('/ai-recipe-finder'),
        backgroundColor: AppTheme.mandarinOrange,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }
}
