import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_theme.dart';
import '../../../data/providers/shopping_list_provider.dart';
import '../widgets/shopping_list_section.dart';
import '../widgets/add_item_input.dart';

class SmartShoppingListPage extends StatefulWidget {
  const SmartShoppingListPage({super.key});

  @override
  State<SmartShoppingListPage> createState() => _SmartShoppingListPageState();
}

class _SmartShoppingListPageState extends State<SmartShoppingListPage> {
  final TextEditingController _itemController = TextEditingController();

  @override
  void dispose() {
    _itemController.dispose();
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
            
            // Shopping List Content
            Expanded(
                child: Consumer<ShoppingListProvider>(
                  builder: (context, shoppingListProvider, child) {
                    final recipeItems = shoppingListProvider.itemsByRecipe;
                    
                    if (recipeItems.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Symbols.shopping_cart, size: 64, color: AppTheme.chocolateBrown.withOpacity(0.2)),
                            const SizedBox(height: 16),
                            Text(
                              'Your shopping list is empty',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: AppTheme.chocolateBrown.withOpacity(0.5),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView(
                      padding: const EdgeInsets.only(bottom: 120),
                      children: recipeItems.entries.map((entry) {
                        final recipeName = entry.key;
                        final items = entry.value;
                        final uncheckedCount = items.where((i) => !i.isChecked).length;
                        
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppTheme.chocolateBrown.withOpacity(0.1),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Theme(
                            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      recipeName,
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.chocolateBrown,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Symbols.delete, size: 20, color: AppTheme.chocolateBrown.withOpacity(0.4)),
                                    onPressed: () {
                                      // Optional: Add confirmation dialog here
                                      shoppingListProvider.removeRecipe(recipeName);
                                    },
                                  ),
                                ],
                              ),
                              subtitle: Text(
                                '$uncheckedCount items to buy',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: uncheckedCount > 0 ? AppTheme.mandarinOrange : AppTheme.successGreen,
                                ),
                              ),
                              children: items.map((item) => _buildShoppingItem(
                                context,
                                item,
                                shoppingListProvider,
                              )).toList(),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
            ),
          ],
        ),
      ),
      
      // Add Item Input
      bottomSheet: AddItemInput(
        controller: _itemController,
        onAddItem: (name, quantity, category, source) {
          context.read<ShoppingListProvider>().addItem(
            name: name,
            quantity: quantity,
            category: category,
            source: source,
          );
          _itemController.clear();
        },
      ),
    );
  }

  Widget _buildHeader() {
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
          // Back Button
          IconButton(
            onPressed: () => context.pop(),
            icon: Icon(
              Symbols.arrow_back_ios,
              color: AppTheme.chocolateBrown,
            ),
          ),
          
          // Title
          Expanded(
            child: Center(
              child: Text(
                'Smart Shopping List',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.chocolateBrown,
                ),
              ),
            ),
          ),
          
          // Spacer for symmetry
          const SizedBox(width: 48),
        ],
      ),
    );
  }


  Widget _buildShoppingItem(
    BuildContext context, 
    ShoppingItem item,
    ShoppingListProvider provider,
  ) {
    return InkWell(
      onTap: () => provider.toggleItemCheck(item.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: AppTheme.chocolateBrown.withOpacity(0.05),
            ),
          ),
        ),
        child: Row(
          children: [
            // Checkbox
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: item.isChecked
                      ? AppTheme.successGreen
                      : AppTheme.chocolateBrown.withOpacity(0.2),
                  width: 2,
                ),
                color: item.isChecked
                    ? AppTheme.successGreen
                    : Colors.transparent,
              ),
              child: item.isChecked
                  ? Icon(
                      Symbols.check,
                      color: Colors.white,
                      size: 16,
                    )
                  : null,
            ),
            
            const SizedBox(width: 12),
            
            // Item Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: item.isChecked
                          ? AppTheme.chocolateBrown.withOpacity(0.5)
                          : AppTheme.chocolateBrown,
                      decoration: item.isChecked ? TextDecoration.lineThrough : null,
                      decorationColor: AppTheme.successGreen,
                    ),
                  ),
                  if (item.quantity.isNotEmpty)
                    Text(
                      item.quantity,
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
