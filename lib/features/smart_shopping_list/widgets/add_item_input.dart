import 'package:flutter/material.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../app/theme/app_theme.dart';

class AddItemInput extends StatefulWidget {
  final TextEditingController controller;
  final Function(String name, String quantity, String category, String source) onAddItem;

  const AddItemInput({
    super.key,
    required this.controller,
    required this.onAddItem,
  });

  @override
  State<AddItemInput> createState() => _AddItemInputState();
}

class _AddItemInputState extends State<AddItemInput> {
  final TextEditingController _sourceController = TextEditingController();
  bool _showDetails = false;

  @override
  void dispose() {
    _sourceController.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.controller.text.isNotEmpty) {
      widget.onAddItem(
        widget.controller.text,
        '1 unit',
        'Other',
        _sourceController.text.trim(),
      );
      _sourceController.clear();
      // Keep focus or clear it? For now just submit.
      // widget.controller.clear(); // Parent clears it
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            AppTheme.offWhite,
            AppTheme.offWhite.withOpacity(0.95),
            AppTheme.offWhite.withOpacity(0),
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_showDetails) ...[
             Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.chocolateBrown.withOpacity(0.1)),
              ),
              child: TextField(
                controller: _sourceController,
                decoration: InputDecoration(
                  hintText: 'Recipe Name (Optional)',
                  border: InputBorder.none,
                  icon: Icon(Symbols.restaurant, size: 16, color: AppTheme.chocolateBrownLight),
                  hintStyle: TextStyle(fontSize: 12, color: AppTheme.chocolateBrownLight),
                ),
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ],
          
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.white
                  : const Color(0xFF2D221A),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: AppTheme.chocolateBrown.withOpacity(0.05),
              ),
            ),
            child: Row(
              children: [
                // Toggle Details Icon
                GestureDetector(
                  onTap: () => setState(() => _showDetails = !_showDetails),
                  child: Icon(
                    _showDetails ? Symbols.expand_less : Symbols.add_circle,
                    color: AppTheme.mandarinOrange,
                    size: 24,
                  ),
                ),
                
                const SizedBox(width: 12),
                
                // Text Input
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    decoration: InputDecoration(
                      hintText: 'Add an item manually...',
                      hintStyle: TextStyle(
                        color: AppTheme.chocolateBrownLight.withOpacity(0.4),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    onSubmitted: (_) => _submit(),
                  ),
                ),
                
                // Send Button
                GestureDetector(
                  onTap: _submit,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppTheme.mandarinOrange,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.mandarinOrange.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Symbols.arrow_upward,
                      color: Colors.white,
                      size: 16,
                      weight: 700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
