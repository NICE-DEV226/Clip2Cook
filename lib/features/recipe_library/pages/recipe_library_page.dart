import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_theme.dart';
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
  
  // Filter states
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
          // Trigger search if we have query or filters
          _performSearch();
        },
      ),
    );
  }

  void _performSearch() {
    final provider = Provider.of<RecipeProvider>(context, listen: false);
    final query = _searchController.text.trim();
    
    // If no query and no filters, reset to local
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

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header with Search
            _buildHeader(),
            // Wait, I updated the definition to take 'bool isOnline' in the previous step content? 
            // NO, I updated the content `Widget _buildHeader(bool isOnline)` to `Widget _buildHeader(bool isOnline)` in previous step 
            // but the replacement content I provided in step 1415 didn't change the signature line itself, 
            // it replaced the BODY starting from `return Container`.
            // So the signature `Widget _buildHeader(bool isOnline)` is likely still there.
            // I should update the calling site to pass `isOnline` (which is fine, it's ignored) or update the signature.
            // Let's update the call site to NOT pass it if I remove it from signature.
            // But I didn't remove it from signature in the previous step.
            // Let's double check step 1415 replacement. 
            // StartLine: 278. 
            // Line 276 is `Widget _buildHeader(bool isOnline) {`.
            // So signature remains. 
            // I should have removed it.
            // I will now update the signature and the call site.
            
            // Category Chips
            CategoryChips(
                selectedCategory: _selectedCategory,
                onCategorySelected: (category) {
                  setState(() {
                    _selectedCategory = category;
                  });
                  
                  final provider = Provider.of<RecipeProvider>(context, listen: false);
                  final currentQuery = _searchController.text.trim();
                  
                  if (category == 'All') {
                     provider.searchRecipes(currentQuery);
                  } else if (category == 'Breakfast') {
                     provider.searchRecipes(currentQuery, type: 'breakfast');
                  } else {
                     // For Lunch/Dinner, append the term to the query if not present, 
                     // or just search for it combined with existing query.
                     // usage: "chicken" + Lunch -> "chicken lunch"
                     final combinedQuery = currentQuery.isEmpty 
                         ? category.toLowerCase() 
                         : '$currentQuery ${category.toLowerCase()}';
                         
                     provider.searchRecipes(combinedQuery, type: 'main course');
                  }
                },
              ),
            
            // Online Search Indicator / Filter Chips
            if (isOnline)
              _buildActiveFilters(),

            if (recipeProvider.isLoading)
              const Expanded(child: Center(child: CircularProgressIndicator())),
            
            // Recipe Grid
            if (!recipeProvider.isLoading)
              Expanded(
                child: Consumer<RecipeProvider>(
                  builder: (context, recipeProvider, child) {
                    final recipes = recipeProvider.recipes;
                    
                    if (recipes.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              recipeProvider.error != null ? Symbols.error : Symbols.search_off, 
                              size: 48, 
                              color: recipeProvider.error != null ? AppTheme.errorRed : Colors.grey
                            ),
                            const SizedBox(height: 16),
                            Text(
                              recipeProvider.error != null 
                                ? 'Error: ${recipeProvider.error}'
                                : (isOnline ? 'No online recipes found.' : 'No recipes found.'),
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: recipeProvider.error != null ? AppTheme.errorRed : Colors.grey
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (isOnline) ...[
                               const SizedBox(height: 16),
                               TextButton(
                                onPressed: _clearSearch,
                                child: const Text('Back to Library'),
                              ),
                            ]
                          ],
                        ),
                      );
                    }

                    return CustomScrollView(
                      slivers: [
                        // Trending Section Header (Only local)
                        // Trending Section Header (Always show for default view if we want, or just remove)
                        if (_selectedCategory == 'All' && _searchController.text.isEmpty && recipes.isNotEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Trending Now',
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.chocolateBrown,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {},
                                    child: Text(
                                      'See all',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: AppTheme.mandarinOrange,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        
                        // Recipe Grid
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                          sliver: SliverGrid(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 0.65,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final recipe = recipes[index];
                                return RecipeGridCard(
                                  recipe: recipe,
                                  onTap: () => context.push('/recipe-details/${recipe.id}'),
                                  onBookmarkToggle: () {
                                    recipeProvider.toggleBookmark(recipe.id);
                                  },
                                );
                              },
                              childCount: recipes.length,
                            ),
                          ),
                        ),
                        
                        // Video to Recipe CTA (Only local for now)
                        if (!isOnline)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: _buildVideoToRecipeCTA(),
                            ),
                          ),
                        
                        // Bottom padding for floating action button
                        const SliverToBoxAdapter(
                          child: SizedBox(height: 100),
                        ),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
      ),
      
      // Floating Action Button
      floatingActionButton: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppTheme.mandarinOrange,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppTheme.mandarinOrange.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.go('/ai-recipe-finder'),
            borderRadius: BorderRadius.circular(28),
            child: Icon(
              Symbols.add,
              color: Colors.white,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? AppTheme.offWhite.withOpacity(0.9)
            : const Color(0xFF2A1F18).withOpacity(0.9),
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).brightness == Brightness.light
                ? AppTheme.chocolateBrown.withOpacity(0.05)
                : Colors.grey.withOpacity(0.2),
          ),
        ),
      ),
      child: Column(
        children: [
          // Top Bar
          Row(
            children: [
              // Profile Icon
              GestureDetector(
                onTap: () => context.go('/user-profile'),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Symbols.account_circle,
                    color: Theme.of(context).brightness == Brightness.light
                        ? AppTheme.chocolateBrown
                        : Colors.white,
                    size: 32,
                  ),
                ),
              ),
              
              // Title
              Expanded(
                child: Center(
                  child: Text(
                    'Cookbook',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              
              // Notifications Button
              IconButton(
                onPressed: () {},
                icon: Icon(
                  Symbols.notifications,
                  color: Theme.of(context).brightness == Brightness.light
                      ? AppTheme.chocolateBrown
                      : Colors.white,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Search Bar with Filter Button
          Row(
            children: [
              Expanded(
                child: CustomSearchBar(
                  controller: _searchController,
                  onChanged: (value) {
                    if (value.isEmpty) {
                      setState(() {}); // Trigger rebuild to clear button visibility if any
                    }
                  },
                  onSubmitted: (value) {
                    _performSearch();
                  },
                ),
              ),
              const SizedBox(width: 12),
              
              // Filter Button
              InkWell(
                onTap: _showFilters,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: (_selectedCuisine != null || _selectedDiet != null || _selectedType != null)
                        ? AppTheme.mandarinOrange
                        : (Theme.of(context).brightness == Brightness.light ? Colors.white : const Color(0xFF2A1F18)),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).brightness == Brightness.light
                          ? AppTheme.chocolateBrown.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.3),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Symbols.tune,
                    color: (_selectedCuisine != null || _selectedDiet != null || _selectedType != null)
                        ? Colors.white
                        : AppTheme.chocolateBrown,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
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
      height: 50,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return Chip(
            label: Text(filters[index]),
            backgroundColor: AppTheme.mandarinOrange.withOpacity(0.1),
            labelStyle: TextStyle(
              color: AppTheme.mandarinOrange,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
            side: BorderSide.none,
            onDeleted: () {
              setState(() {
                if (filters[index].startsWith('Cuisine')) _selectedCuisine = null;
                if (filters[index].startsWith('Diet')) _selectedDiet = null;
                if (filters[index].startsWith('Type')) _selectedType = null;
              });
              _performSearch();
            },
          );
        },
      ),
    );
  }

  Widget _buildVideoToRecipeCTA() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.mandarinOrange.withOpacity(0.2),
        ),
        color: AppTheme.mandarinOrange.withOpacity(0.1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Video to Recipe',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.chocolateBrown,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Generate recipes from TikTok or Reels links.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.chocolateBrown.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          
          // Magic Button
          GestureDetector(
            onTap: () => context.go('/ai-recipe-finder'),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppTheme.mandarinOrange,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.mandarinOrange.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Symbols.magic_button,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<RecipeModel> _getFilteredRecipes(List<RecipeModel> allRecipes) {
    var filtered = allRecipes;
    
    // Filter by category
    if (_selectedCategory != 'All') {
      filtered = filtered.where((recipe) => recipe.category == _selectedCategory).toList();
    }
    
    // Filter by search query (local)
    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      filtered = filtered.where((recipe) =>
        recipe.title.toLowerCase().contains(query) ||
        recipe.description.toLowerCase().contains(query) ||
        recipe.ingredients.any((ingredient) => ingredient.toLowerCase().contains(query))
      ).toList();
    }
    
    return filtered;
  }
}
