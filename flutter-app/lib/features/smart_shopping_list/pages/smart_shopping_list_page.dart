import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/gradient_scaffold.dart';
import '../../../app/widgets/glass_card.dart';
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
    return GradientScaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: Consumer<ShoppingListProvider>(
                builder: (context, provider, _) {
                  final recipeItems = provider.itemsByRecipe;
                  if (recipeItems.isEmpty) return _buildEmptyState();
                  
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
                    itemCount: recipeItems.length,
                    itemBuilder: (context, index) {
                      final entry = recipeItems.entries.elementAt(index);
                      return _buildRecipeSection(entry.key, entry.value, provider);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomSheet: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.only(bottom: 24),
        child: AddItemInput(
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
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => context.pop(),
                child: GlassCard(
                  padding: const EdgeInsets.all(10),
                  borderRadius: 14,
                  child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                ),
              ),
              const SizedBox(width: 16),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PROVISIONING',
                    style: TextStyle(color: Colors.white24, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 2),
                  ),
                  Text(
                    'Shopping List',
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                  ),
                ],
              ),
            ],
          ),
          _buildMoreOptions(),
        ],
      ),
    );
  }

  Widget _buildMoreOptions() {
    return GlassCard(
      borderRadius: 14,
      padding: const EdgeInsets.all(10),
      child: const Icon(Icons.more_horiz, color: Colors.white70),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 24),
          const Text(
            'List is Empty',
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            'Add ingredients from a recipe\nto start your shopping.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withOpacity(0.3), height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeSection(String recipeName, List<ShoppingItem> items, ShoppingListProvider provider) {
    final uncheckedCount = items.where((i) => !i.isChecked).length;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: GlassCard(
        padding: EdgeInsets.zero,
        borderRadius: 24,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipeName.toUpperCase(),
                          style: const TextStyle(color: AppTheme.basilGreen, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$uncheckedCount ITEMS REMAINING',
                          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => provider.removeRecipe(recipeName),
                    child: Icon(Icons.delete_outline, color: Colors.white.withOpacity(0.2), size: 20),
                  ),
                ],
              ),
            ),
            Divider(color: Colors.white.withOpacity(0.05), height: 1),
            ...items.map((item) => _buildShoppingItem(item, provider)),
          ],
        ),
      ),
    );
  }

  Widget _buildShoppingItem(ShoppingItem item, ShoppingListProvider provider) {
    return InkWell(
      onTap: () => provider.toggleItemCheck(item.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.02))),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: item.isChecked ? AppTheme.basilGreen : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: item.isChecked ? AppTheme.basilGreen : Colors.white.withOpacity(0.1)),
              ),
              child: item.isChecked ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: TextStyle(
                      color: item.isChecked ? Colors.white24 : Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      decoration: item.isChecked ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (item.quantity.isNotEmpty)
                    Text(
                      item.quantity,
                      style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 13, fontWeight: FontWeight.bold),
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
