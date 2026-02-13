import 'package:flutter/material.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../app/theme/app_theme.dart';

class IngredientItem extends StatefulWidget {
  final String name;

  const IngredientItem({
    super.key,
    required this.name,
  });

  @override
  State<IngredientItem> createState() => _IngredientItemState();
}

class _IngredientItemState extends State<IngredientItem> {
  bool _isChecked = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isChecked = !_isChecked;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            // Checkbox
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: _isChecked
                      ? AppTheme.basilGreen
                      : AppTheme.chocolateBrown.withOpacity(0.2),
                  width: 2,
                ),
                color: _isChecked
                    ? AppTheme.basilGreen.withOpacity(0.1)
                    : Colors.transparent,
              ),
              child: Icon(
                Symbols.check,
                color: _isChecked ? AppTheme.basilGreen : Colors.transparent,
                size: 18,
              ),
            ),
            
            const SizedBox(width: 12),
            
            // Ingredient Name
            Expanded(
              child: Text(
                widget.name,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.chocolateBrown,
                  fontWeight: _isChecked ? FontWeight.w400 : FontWeight.w500,
                  decoration: _isChecked ? TextDecoration.lineThrough : null,
                  decorationColor: AppTheme.successGreen,
                  decorationThickness: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
