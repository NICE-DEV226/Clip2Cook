import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/glass_card.dart';

class CategoryChips extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  const CategoryChips({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  static const List<String> categories = [
    'All',
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedCategory == category;
          
          return GestureDetector(
            onTap: () => onCategorySelected(category),
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              borderRadius: 12,
              baseColor: isSelected ? AppTheme.mandarinOrange.withOpacity(0.3) : Colors.white.withOpacity(0.05),
              child: Text(
                category.toUpperCase(),
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 11,
                  letterSpacing: 1,
                  color: isSelected ? Colors.white : Colors.white.withOpacity(0.4),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
