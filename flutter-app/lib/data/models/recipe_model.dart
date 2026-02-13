class RecipeModel {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final int cookTime;
  final int prepTime;
  final String difficulty;
  final String origin;
  final List<String> ingredients;
  final List<String> instructions;
  final double rating;
  final int servings;
  final List<String> dietaryTags;
  final String category;
  final bool isAiGenerated;
  final bool isBookmarked;
  final bool isFavorite;
  final String videoUrl;
  final DateTime createdAt;
  
  // Nutrition Data
  final double? calories;
  final String? protein;
  final String? fat;
  final String? carbs;

  RecipeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.cookTime,
    this.prepTime = 0,
    required this.difficulty,
    required this.origin,
    required this.ingredients,
    required this.instructions,
    required this.rating,
    required this.servings,
    this.dietaryTags = const [],
    required this.category,
    this.isAiGenerated = false,
    this.isBookmarked = false,
    this.isFavorite = false,
    this.videoUrl = '',
    required this.createdAt,
    this.calories,
    this.protein,
    this.fat,
    this.carbs,
  });

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      imageUrl: json['imageUrl'] as String,
      cookTime: json['cookTime'] is int ? json['cookTime'] as int : (json['cookTime'] as num).toInt(),
      prepTime: json['prepTime'] != null ? (json['prepTime'] as num).toInt() : 0,
      difficulty: json['difficulty'] as String,
      origin: json['origin'] as String,
      ingredients: List<String>.from(json['ingredients'] as List),
      instructions: List<String>.from(json['instructions'] as List),
      rating: (json['rating'] as num).toDouble(),
      servings: json['servings'] is int ? json['servings'] as int : (json['servings'] as num).toInt(),
      dietaryTags: List<String>.from(json['dietaryTags'] as List? ?? []),
      category: json['category'] as String,
      isAiGenerated: json['isAiGenerated'] as bool? ?? false,
      isBookmarked: json['isBookmarked'] as bool? ?? false,
      isFavorite: json['isFavorite'] as bool? ?? false,
      videoUrl: json['videoUrl'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      calories: (json['calories'] as num?)?.toDouble(),
      protein: json['protein'] as String?,
      fat: json['fat'] as String?,
      carbs: json['carbs'] as String?,
    );
  }

  factory RecipeModel.fromSpoonacular(Map<String, dynamic> json) {
    // Extract ingredients if available
    // Extract ingredients if available
    List<String> ingredients = [];
    if (json['extendedIngredients'] != null) {
      ingredients = (json['extendedIngredients'] as List).map((i) {
        // Construct a clean string: "2 cups Flour"
        // Use 'original' as fallback, but prefer constructing from parts to avoid "2 14.5 oz" confusion
        final amount = (i['amount'] as num?)?.toStringAsFixed(2).replaceAll(RegExp(r'\.00$'), '') ?? '';
        final unit = i['unit'] as String? ?? '';
        final name = i['nameClean'] as String? ?? i['name'] as String? ?? '';
        
        if (name.isNotEmpty) {
           return '$amount $unit $name'.trim();
        }
        return i['original'] as String;
      }).toList();
    }

    // Extract instructions if available
    List<String> instructions = [];
    if (json['analyzedInstructions'] != null &&
        (json['analyzedInstructions'] as List).isNotEmpty) {
      var steps = json['analyzedInstructions'][0]['steps'] as List;
      instructions = steps.map((s) => s['step'] as String).toList();
    }

    // Clean summary (remove HTML)
    String description = json['summary'] ?? '';
    description = description.replaceAll(RegExp(r'<[^>]*>'), ''); // Simple HTML strip

    // Extract nutrition
    double? calories;
    String? protein;
    String? fat;
    String? carbs;

    if (json['nutrition'] != null && json['nutrition']['nutrients'] != null) {
      final nutrients = json['nutrition']['nutrients'] as List;
      for (var n in nutrients) {
        if (n['name'] == 'Calories') calories = (n['amount'] as num).toDouble();
        if (n['name'] == 'Protein') protein = '${n['amount']}${n['unit']}';
        if (n['name'] == 'Fat') fat = '${n['amount']}${n['unit']}';
        if (n['name'] == 'Carbohydrates') carbs = '${n['amount']}${n['unit']}';
      }
    }

    return RecipeModel(
      id: json['id'].toString(), // Convert int ID to String
      title: json['title'] as String,
      description: description,
      imageUrl: json['image'] as String? ?? 'https://via.placeholder.com/150',
      cookTime: json['readyInMinutes'] as int? ?? 0,
      prepTime: 0,
      difficulty: 'Medium', // Default as API doesn't provide this directly
      origin: (json['cuisines'] as List?)?.isNotEmpty == true
          ? (json['cuisines'] as List).first as String
          : 'International',
      ingredients: ingredients,
      instructions: instructions,
      rating: ((json['spoonacularScore'] as num?)?.toDouble() ?? 0.0) / 20.0,
      servings: json['servings'] as int? ?? 1,
      dietaryTags: (json['diets'] as List?)?.map((e) => e.toString()).toList() ?? [],
      category: (json['dishTypes'] as List?)?.isNotEmpty == true
          ? (json['dishTypes'] as List).first as String
          : 'Main Course',
      isAiGenerated: false,
      isBookmarked: false,
      isFavorite: false,
      createdAt: DateTime.now(),
      calories: calories,
      protein: protein,
      fat: fat,
      carbs: carbs,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'cookTime': cookTime,
      'prepTime': prepTime,
      'difficulty': difficulty,
      'origin': origin,
      'ingredients': ingredients,
      'instructions': instructions,
      'rating': rating,
      'servings': servings,
      'dietaryTags': dietaryTags,
      'category': category,
      'isAiGenerated': isAiGenerated,
      'isBookmarked': isBookmarked,
      'isFavorite': isFavorite,
      'videoUrl': videoUrl,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  RecipeModel copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    int? cookTime,
    int? prepTime,
    String? difficulty,
    String? origin,
    List<String>? ingredients,
    List<String>? instructions,
    double? rating,
    int? servings,
    List<String>? dietaryTags,
    String? category,
    bool? isAiGenerated,
    bool? isBookmarked,
    bool? isFavorite,
    String? videoUrl,
    DateTime? createdAt,
  }) {
    return RecipeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      cookTime: cookTime ?? this.cookTime,
      prepTime: prepTime ?? this.prepTime,
      difficulty: difficulty ?? this.difficulty,
      origin: origin ?? this.origin,
      ingredients: ingredients ?? this.ingredients,
      instructions: instructions ?? this.instructions,
      rating: rating ?? this.rating,
      servings: servings ?? this.servings,
      dietaryTags: dietaryTags ?? this.dietaryTags,
      category: category ?? this.category,
      isAiGenerated: isAiGenerated ?? this.isAiGenerated,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isFavorite: isFavorite ?? this.isFavorite,
      videoUrl: videoUrl ?? this.videoUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
