import 'package:flutter/material.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../app/theme/app_theme.dart';
import '../../../data/providers/shopping_list_provider.dart';

class ShoppingListSection extends StatelessWidget {
  final String category;
  final List<ShoppingItem> items;
  final ValueChanged<String> onItemToggle;

  const ShoppingListSection({
    super.key,
    required this.category,
    required this.items,
    required this.onItemToggle,
  });

  @override
  Widget build(BuildContext context) {
    final uncheckedItems = items.where((item) => !item.isChecked).toList();
    final checkedItems = items.where((item) => item.isChecked).toList();
    
    return Column(
      children: [
        // Section Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                category,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.chocolateBrown,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.mandarinOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${uncheckedItems.length} items',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.mandarinOrange,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // Unchecked Items
        ...uncheckedItems.map((item) => _buildShoppingItem(
          context,
          item: item,
          isChecked: false,
        )),
        
        // Checked Items (if any)
        if (checkedItems.isNotEmpty) ...[
          ...checkedItems.map((item) => _buildShoppingItem(
            context,
            item: item,
            isChecked: true,
          )),
        ],
      ],
    );
  }

  Widget _buildShoppingItem(
    BuildContext context, {
    required ShoppingItem item,
    required bool isChecked,
  }) {
    return GestureDetector(
      onTap: () => onItemToggle(item.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: AppTheme.chocolateBrown.withOpacity(0.05),
            ),
          ),
        ),
        child: Row(
          children: [
            // Custom Checkbox
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isChecked
                      ? AppTheme.successGreen
                      : AppTheme.chocolateBrown.withOpacity(0.2),
                  width: 2,
                ),
                color: isChecked
                    ? AppTheme.successGreen
                    : Colors.transparent,
              ),
              child: isChecked
                  ? Icon(
                      Symbols.check,
                      color: Colors.white,
                      size: 16,
                    )
                  : null,
            ),
            
            const SizedBox(width: 12),
            
            // Item Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isChecked
                          ? AppTheme.successGreen.withOpacity(0.7)
                          : AppTheme.chocolateBrown,
                      decoration: isChecked ? TextDecoration.lineThrough : null,
                      decorationColor: AppTheme.successGreen,
                      decorationThickness: 2,
                    ),
                  ),
                  if (item.source.isNotEmpty || item.quantity.isNotEmpty)
                    Text(
                      item.source.isNotEmpty ? item.source : item.quantity,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.chocolateBrownLight,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
