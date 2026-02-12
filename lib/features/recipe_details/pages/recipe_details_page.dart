import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_theme.dart';
import '../../../data/models/recipe_model.dart';
import '../../../data/providers/recipe_provider.dart';
import '../../../data/providers/shopping_list_provider.dart';
import '../widgets/ingredient_item.dart';

class RecipeDetailsPage extends StatefulWidget {
  final String recipeId;

  const RecipeDetailsPage({
    super.key,
    required this.recipeId,
  });

  @override
  State<RecipeDetailsPage> createState() => _RecipeDetailsPageState();
}

class _RecipeDetailsPageState extends State<RecipeDetailsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isFavorite = false;
  bool _isBookmarked = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    
    // Fetch full details if it's an online recipe (numeric ID)
    if (int.tryParse(widget.recipeId) != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<RecipeProvider>().getRecipeDetails(widget.recipeId);
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RecipeProvider>(
      builder: (context, recipeProvider, child) {
        final recipe = recipeProvider.getRecipeById(widget.recipeId);
        
        if (recipe == null) {
          return Scaffold(
            body: Center(
              child: Text(
                'Recipe not found',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          );
        }

        _isFavorite = recipe.isFavorite;
        _isBookmarked = recipe.isBookmarked;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // Hero Image with Back and Action Buttons
              _buildHeroImage(recipe),
              
              // Recipe Content
              SliverToBoxAdapter(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.offWhite,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Recipe Title and Description
                      _buildRecipeHeader(recipe),
                      
                      // Recipe Stats
                      _buildRecipeStats(recipe),
                      
                      // Tab Bar
                      _buildTabBar(),
                      
                      // Tab Content
                      _buildTabContent(recipe),
                    ],
                  ),
                ),
              ),
            ],
          ),
          
          // Bottom Action Button
          bottomNavigationBar: _buildBottomActionBar(recipe),
        );
      },
    );
  }

  Widget _buildHeroImage(RecipeModel recipe) {
    return SliverAppBar(
      expandedHeight: 400,
      pinned: false,
      backgroundColor: Colors.transparent,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppTheme.chocolateBrown.withOpacity(0.05),
            ),
          ),
          child: IconButton(
            onPressed: () => context.pop(),
            icon: Icon(
              Symbols.arrow_back_ios_new,
              color: AppTheme.chocolateBrown,
            ),
          ),
        ),
      ),
      actions: [
        // Favorite Button
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppTheme.chocolateBrown.withOpacity(0.05),
              ),
            ),
            child: IconButton(
              onPressed: () => _toggleFavorite(recipe.id),
              icon: Icon(
                Symbols.favorite,
                color: _isFavorite ? AppTheme.basilGreen : AppTheme.chocolateBrown,
                fill: _isFavorite ? 1 : 0,
              ),
            ),
          ),
        ),
        
        // Share Button
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppTheme.chocolateBrown.withOpacity(0.05),
              ),
            ),
            child: IconButton(
              onPressed: () {},
              icon: Icon(
                Symbols.share,
                color: AppTheme.chocolateBrown,
              ),
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Recipe Image
            Image.network(
              recipe.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[300],
                  child: Icon(
                    Symbols.restaurant,
                    color: Colors.grey[600],
                    size: 64,
                  ),
                );
              },
            ),
            
            // Gradient Overlay
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Color(0x99000000),
                    Color(0x00000000),
                  ],
                ),
              ),
            ),
            
            // AI Badge
            if (recipe.isAiGenerated)
              Positioned(
                bottom: 24,
                left: 24,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.mandarinOrange,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Symbols.auto_awesome,
                        color: Colors.white,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'AI GENERATED',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecipeHeader(RecipeModel recipe) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            recipe.title,
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.chocolateBrown,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            recipe.description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.chocolateBrown.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeStats(RecipeModel recipe) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.basilGreen.withOpacity(0.1),
        ),
        color: AppTheme.basilGreen.withOpacity(0.05),
      ),
      child: Row(
        children: [
          // Cook Time
          Expanded(
            child: Column(
              children: [
                Icon(
                  Symbols.schedule,
                  color: AppTheme.basilGreen,
                  size: 24,
                ),
                const SizedBox(height: 4),
                Text(
                  '${recipe.cookTime} min',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.chocolateBrown,
                  ),
                ),
                Text(
                  'Cook Time',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppTheme.chocolateBrown.withOpacity(0.6),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          // Divider
          Container(
            width: 1,
            height: 40,
            color: AppTheme.basilGreen.withOpacity(0.2),
          ),
          
          // Difficulty
          Expanded(
            child: Column(
              children: [
                Icon(
                  Symbols.bar_chart,
                  color: AppTheme.basilGreen,
                  size: 24,
                ),
                const SizedBox(height: 4),
                Text(
                  recipe.difficulty,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.chocolateBrown,
                  ),
                ),
                Text(
                  'Difficulty',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppTheme.chocolateBrown.withOpacity(0.6),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          // Divider
          Container(
            width: 1,
            height: 40,
            color: AppTheme.basilGreen.withOpacity(0.2),
          ),
          
          // Origin
          Expanded(
            child: Column(
              children: [
                Icon(
                  Symbols.public,
                  color: AppTheme.basilGreen,
                  size: 24,
                ),
                const SizedBox(height: 4),
                Text(
                  recipe.origin,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.chocolateBrown,
                  ),
                ),
                Text(
                  'Origin',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppTheme.chocolateBrown.withOpacity(0.6),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppTheme.chocolateBrown.withOpacity(0.1),
          ),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: AppTheme.chocolateBrown,
        unselectedLabelColor: AppTheme.chocolateBrown.withOpacity(0.5),
        labelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
        indicatorColor: AppTheme.mandarinOrange,
        indicatorWeight: 3,
        tabs: const [
          Tab(text: 'Ingredients'),
          Tab(text: 'Instructions'),
          Tab(text: 'Nutrition'),
        ],
      ),
    );
  }

  Widget _buildTabContent(RecipeModel recipe) {
    return SizedBox(
      height: 300, // Fixed height for tab content
      child: TabBarView(
        controller: _tabController,
        children: [
          // Ingredients Tab
          _buildIngredientsList(recipe),
          
          // Instructions Tab
          _buildInstructionsList(recipe),

          // Nutrition Tab
          _buildNutritionInfo(recipe),
        ],
      ),
    );
  }

  Widget _buildNutritionInfo(RecipeModel recipe) {
    if (recipe.calories == null && recipe.protein == null) {
      return Center(
        child: Text(
          'Nutrition information not available',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.5,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildNutritionCard('Calories', '${recipe.calories?.round() ?? "-"}', 'kcal'),
          _buildNutritionCard('Protein', recipe.protein ?? '-', ''),
          _buildNutritionCard('Fat', recipe.fat ?? '-', ''),
          _buildNutritionCard('Carbs', recipe.carbs ?? '-', ''),
        ],
      ),
    );
  }

  Widget _buildNutritionCard(String label, String value, String unit) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.offWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.chocolateBrown.withOpacity(0.1)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppTheme.chocolateBrown.withOpacity(0.6),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: AppTheme.chocolateBrown,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 2),
                Text(
                  unit,
                  style: TextStyle(
                    color: AppTheme.chocolateBrown.withOpacity(0.6),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientsList(RecipeModel recipe) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: ListView.separated(
        itemCount: recipe.ingredients.length,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final ingredient = recipe.ingredients[index];
          return IngredientItem(
            name: ingredient,
          );
        },
      ),
    );
  }

  Widget _buildInstructionsList(RecipeModel recipe) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: ListView.separated(
        itemCount: recipe.instructions.length,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final instruction = recipe.instructions[index];
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step Number
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppTheme.mandarinOrange,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Instruction Text
              Expanded(
                child: Text(
                  instruction,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.chocolateBrown,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBottomActionBar(RecipeModel recipe) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        border: Border(
          top: BorderSide(
            color: AppTheme.chocolateBrown.withOpacity(0.05),
          ),
        ),
      ),
      child: ElevatedButton.icon(
        onPressed: () => _addToShoppingList(recipe),
        icon: Icon(
          Symbols.shopping_basket,
          color: Colors.white,
        ),
        label: Text(
          'Add to Shopping List',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.mandarinOrange,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 8,
          shadowColor: AppTheme.mandarinOrange.withOpacity(0.3),
        ),
      ),
    );
  }

  String _getIngredientQuantity(String ingredient, int index) {
    // Mock quantities based on index
    final quantities = ['200g', '2 tbsp', '1 pc', '2 slices', '500ml'];
    return quantities[index % quantities.length];
  }

  void _toggleFavorite(String recipeId) {
    setState(() {
      _isFavorite = !_isFavorite;
    });
    context.read<RecipeProvider>().toggleFavorite(recipeId);
  }

  void _addToShoppingList(RecipeModel recipe) {
    final shoppingListProvider = context.read<ShoppingListProvider>();
    
    for (final ingredient in recipe.ingredients) {
      shoppingListProvider.addItem(
        name: ingredient,
        quantity: '1', // Default quantity since raw string contains everything
        category: _getIngredientCategory(ingredient),
        source: recipe.title,
      );
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${recipe.ingredients.length} items to shopping list'),
        backgroundColor: AppTheme.successGreen,
      ),
    );
  }

  String _getIngredientCategory(String ingredient) {
    // Simple categorization based on ingredient name
    final lowerIngredient = ingredient.toLowerCase();
    if (lowerIngredient.contains('basil') || lowerIngredient.contains('tomato') || 
        lowerIngredient.contains('garlic') || lowerIngredient.contains('avocado')) {
      return 'Produce';
    } else if (lowerIngredient.contains('oil') || lowerIngredient.contains('sauce') ||
        lowerIngredient.contains('glaze')) {
      return 'Pantry';
    } else if (lowerIngredient.contains('chicken') || lowerIngredient.contains('salmon') ||
        lowerIngredient.contains('shrimp')) {
      return 'Meat & Seafood';
    } else {
      return 'Other';
    }
  }
}
