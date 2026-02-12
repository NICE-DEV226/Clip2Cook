import 'package:flutter/material.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../app/theme/app_theme.dart';
import '../../../data/models/recipe_model.dart';

class TrendingRecipeCard extends StatelessWidget {
  final RecipeModel recipe;
  final VoidCallback onTap;

  const TrendingRecipeCard({
    super.key,
    required this.recipe,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.chocolateBrown.withOpacity(0.05),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Recipe Image
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey[200],
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  recipe.imageUrl,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[300],
                      child: Icon(
                        Symbols.restaurant,
                        color: Colors.grey[600],
                        size: 32,
                      ),
                    );
                  },
                ),
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Recipe Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge
                  _buildBadge(),
                  
                  const SizedBox(height: 4),
                  
                  // Recipe Title
                  Text(
                    recipe.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.chocolateBrown,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Time and Items Info
                  Row(
                    children: [
                      // Cook Time
                      Row(
                        children: [
                          Icon(
                            Symbols.schedule,
                            size: 14,
                            color: AppTheme.chocolateBrownLight,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${recipe.cookTime} min',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.chocolateBrownLight,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(width: 12),
                      
                      // Ingredients Count
                      Row(
                        children: [
                          Icon(
                            Symbols.restaurant,
                            size: 14,
                            color: AppTheme.chocolateBrownLight,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${recipe.ingredients.length} items',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.chocolateBrownLight,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Arrow Button
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.offWhite,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Icon(
                Symbols.chevron_right,
                color: AppTheme.basilGreen,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge() {
    String badgeText;
    Color badgeColor;
    
    if (recipe.isAiGenerated) {
      badgeText = 'AI EXTRACTED';
      badgeColor = AppTheme.basilGreen;
    } else if (recipe.rating >= 4.8) {
      badgeText = 'VIRAL RECIPE';
      badgeColor = AppTheme.basilGreen;
    } else {
      badgeText = 'RECENTLY VIEWED';
      badgeColor = AppTheme.basilGreen;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        badgeText,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
          color: badgeColor,
        ),
      ),
    );
  }
}
