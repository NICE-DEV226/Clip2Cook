import 'package:flutter/foundation.dart';
import '../../services/clip2cook_api.dart';
import '../../services/auth_service.dart';
import '../../services/spoonacular_service.dart';
import '../models/recipe_model.dart';

class RecipeProvider extends ChangeNotifier {
  List<RecipeModel> _recipes = [];
  List<RecipeModel> _trendingRecipes = [];
  List<RecipeModel> _bookmarkedRecipes = [];
  List<RecipeModel> _favoriteRecipes = [];
  bool _isLoading = false;
  String? _error;

  List<RecipeModel> get recipes => _recipes;
  List<RecipeModel> get trendingRecipes => _trendingRecipes;
  List<RecipeModel> get bookmarkedRecipes => _bookmarkedRecipes;
  List<RecipeModel> get favoriteRecipes => _favoriteRecipes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final SpoonacularService _spoonacularService = SpoonacularService();
  final AuthService _authService = AuthService();
  bool _isOnlineSearch = false;
  
  bool get isOnlineSearch => _isOnlineSearch;

  // ... (previous getters)

  RecipeProvider() {
    print("--------------------------------------------------");
    print("RecipeProvider Initialized - Syncing Favorites & Data");
    print("--------------------------------------------------");
    _init();
  }

  Future<void> _init() async {
    await fetchFavorites();
    await searchRecipes('');
  }

  Future<void> fetchFavorites() async {
    try {
      final token = await _authService.getToken();
      if (token != null) {
        final favorites = await Clip2CookApi.getFavorites(token);
        _favoriteRecipes = favorites;
        notifyListeners();
      }
    } catch (e) {
      print("Error fetching favorites: $e");
    }
  }

  Future<void> searchRecipes(String query, {String? cuisine, String? diet, String? type}) async {
    _setLoading(true);
    _isOnlineSearch = true;
    try {
      // Allow empty query to fetch popular/random recipes
      final results = await _spoonacularService.searchRecipes(
        query: query,
        cuisine: cuisine,
        diet: diet,
        type: type,
      );
      
      _recipes = results;
      _error = null;
    } catch (e) {
      _error = e.toString();
      _recipes = []; 
    } finally {
      _setLoading(false);
    }
  }

  // Helper to reset to initial state (popular recipes)
  void resetToLocal() {
    searchRecipes('');
  }

  void toggleBookmark(String recipeId) {
    final recipeIndex = _recipes.indexWhere((r) => r.id == recipeId);
    if (recipeIndex != -1) {
      final recipe = _recipes[recipeIndex];
      _recipes[recipeIndex] = recipe.copyWith(isBookmarked: !recipe.isBookmarked);
      
      if (recipe.isBookmarked) {
        _bookmarkedRecipes.remove(recipe);
      } else {
        _bookmarkedRecipes.add(recipe);
      }
      
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(RecipeModel recipe) async {
    final isFavorite = _favoriteRecipes.any((r) => r.id == recipe.id);
    final token = await _authService.getToken();

    try {
      if (isFavorite) {
        // Optimistic remove
        _favoriteRecipes.removeWhere((r) => r.id == recipe.id);
        notifyListeners();
        
        if (token != null) {
          await Clip2CookApi.removeFavorite(recipe.id, token);
        }
      } else {
        // Optimistic add
        final newFavorite = recipe.copyWith(isFavorite: true);
        _favoriteRecipes.add(newFavorite);
        notifyListeners();

        if (token != null) {
          await Clip2CookApi.addFavorite(recipe, token);
        }
      }
      
      // Update local recipe state if it exists in current list
      final index = _recipes.indexWhere((r) => r.id == recipe.id);
      if (index != -1) {
        _recipes[index] = _recipes[index].copyWith(isFavorite: !isFavorite);
        notifyListeners();
      }
    } catch (e) {
      print("Error toggling favorite: $e");
      // Rollback on error if needed, but optimistic UI is usually enough for MVP
      await fetchFavorites(); // Resync with server
    }
  }

  RecipeModel? getRecipeById(String id) {
    try {
      return _recipes.firstWhere((recipe) => recipe.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<RecipeModel?> getRecipeDetails(String id) async {
    // If it's a numeric ID, it's likely Spoonacular
    if (int.tryParse(id) != null) {
      try {
        final fullRecipe = await _spoonacularService.getRecipeDetails(id);
        
        // Update the local list item with full details, preserving local state
        final index = _recipes.indexWhere((r) => r.id == id);
        if (index != -1) {
          final oldRecipe = _recipes[index];
          final updatedRecipe = fullRecipe.copyWith(
            isBookmarked: oldRecipe.isBookmarked,
            isFavorite: oldRecipe.isFavorite,
          );
          _recipes[index] = updatedRecipe;
          notifyListeners();
          return updatedRecipe;
        }
        
        return fullRecipe;
      } catch (e) {
        print("Error fetching Spoonacular details: $e");
        return null; // Or rethrow
      }
    }
    
    // Otherwise check local
    try {
      return _recipes.firstWhere((recipe) => recipe.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> shareRecipe(RecipeModel recipe) async {
    // Simuler un appel API pour générer un lien de partage
    await Future.delayed(const Duration(seconds: 1));
    print("Recipe shared: ${recipe.title}");
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
