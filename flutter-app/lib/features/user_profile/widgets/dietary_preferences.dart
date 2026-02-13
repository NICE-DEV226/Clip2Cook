import 'package:flutter/material.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_theme.dart';
import '../../../data/providers/user_provider.dart';

class DietaryPreferences extends StatelessWidget {
  const DietaryPreferences({super.key});

  static const List<String> availablePreferences = [
    'Vegetarian',
    'Gluten-Free',
    'High Protein',
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final user = userProvider.user;
        
        return Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Dietary Preferences',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      // Handle save changes
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Preferences saved'),
                          backgroundColor: AppTheme.successGreen,
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: AppTheme.mandarinOrange.withOpacity(0.1),
                      foregroundColor: AppTheme.mandarinOrange,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      'Save Changes',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.mandarinOrange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Preference Chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: availablePreferences.map((preference) {
                  final isSelected = user.dietaryPreferences.contains(preference);
                  
                  return GestureDetector(
                    onTap: () {
                      userProvider.toggleDietaryPreference(preference);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.mandarinOrange
                            : Theme.of(context).brightness == Brightness.light
                                ? Colors.white
                                : const Color(0xFF2A1F18),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : Theme.of(context).brightness == Brightness.light
                                  ? Colors.grey[100]!
                                  : Colors.grey[800]!,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppTheme.mandarinOrange.withOpacity(0.2),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isSelected)
                            Icon(
                              Symbols.check,
                              color: Colors.white,
                              size: 16,
                            ),
                          if (isSelected) const SizedBox(width: 4),
                          Text(
                            preference,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : Theme.of(context).brightness == Brightness.light
                                      ? AppTheme.chocolateBrown
                                      : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            
            // Add New Preference
            Padding(
              padding: const EdgeInsets.all(16),
              child: GestureDetector(
                onTap: () {
                  // Handle add new preference
                  _showAddPreferenceDialog(context, userProvider);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).brightness == Brightness.light
                          ? Colors.grey[200]!
                          : Colors.grey[700]!,
                      style: BorderStyle.solid,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Symbols.add,
                        color: Theme.of(context).brightness == Brightness.light
                            ? Colors.grey[400]!
                            : Colors.grey[600]!,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Add New',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).brightness == Brightness.light
                              ? Colors.grey[400]!
                              : Colors.grey[600]!,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showAddPreferenceDialog(BuildContext context, UserProvider userProvider) {
    final TextEditingController controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Dietary Preference'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Enter preference name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                userProvider.toggleDietaryPreference(controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
