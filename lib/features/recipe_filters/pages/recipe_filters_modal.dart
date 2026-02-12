import 'package:flutter/material.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../app/theme/app_theme.dart';

class RecipeFiltersModal extends StatefulWidget {
  const RecipeFiltersModal({super.key});

  @override
  State<RecipeFiltersModal> createState() => _RecipeFiltersModalState();
}

class _RecipeFiltersModalState extends State<RecipeFiltersModal> {
  // Selected filters
  String _selectedCuisine = '';
  String _selectedDietary = '';
  String _selectedCookingTime = '';
  String _selectedSortBy = 'AI Match Score';

  // Available options
  static const List<String> cuisines = [
    'Italian',
    'Japanese',
    'Mexican',
    'Indian',
    'French',
    'Thai',
  ];

  static const List<String> dietaryRestrictions = [
    'Vegan',
    'Keto',
    'Gluten-free',
    'Vegetarian',
    'Paleo',
  ];

  static const List<Map<String, String>> cookingTimes = [
    {'label': '< 15 min', 'icon': 'bolt'},
    {'label': '15-30 min', 'icon': 'schedule'},
    {'label': '30+ min', 'icon': 'timer'},
  ];

  static const List<String> sortByOptions = [
    'AI Match Score',
    'Most Popular',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: AppTheme.offWhite,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(40),
          topRight: Radius.circular(40),
        ),
      ),
      child: Column(
        children: [
          // Handle Bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 6,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filters',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.chocolateBrown,
                  ),
                ),
                TextButton(
                  onPressed: _resetFilters,
                  child: Text(
                    'Reset',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.mandarinOrange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Filter Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Country/Cuisine Section
                  _buildCuisineSection(),
                  
                  const SizedBox(height: 32),
                  
                  // Dietary Restrictions Section
                  _buildDietarySection(),
                  
                  const SizedBox(height: 32),
                  
                  // Cooking Time Section
                  _buildCookingTimeSection(),
                  
                  const SizedBox(height: 32),
                  
                  // Sort By Section
                  _buildSortBySection(),
                  
                  const SizedBox(height: 150), // Bottom padding for apply button
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCuisineSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Country / Cuisine',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.chocolateBrown,
          ),
        ),
        const SizedBox(height: 12),
        
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: cuisines.map((cuisine) {
            final isSelected = _selectedCuisine == cuisine;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCuisine = isSelected ? '' : cuisine;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.basilGreen
                      : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? Colors.transparent
                        : Colors.grey[100]!,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppTheme.basilGreen.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  cuisine,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? Colors.white
                        : AppTheme.chocolateBrown,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDietarySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Symbols.restaurant,
              color: AppTheme.basilGreen,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'Dietary Restrictions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.chocolateBrown,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: dietaryRestrictions.map((restriction) {
            final isSelected = _selectedDietary == restriction;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedDietary = isSelected ? '' : restriction;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.basilGreen
                      : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? Colors.transparent
                        : Colors.grey[100]!,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppTheme.basilGreen.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  restriction,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? Colors.white
                        : AppTheme.chocolateBrown,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCookingTimeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cooking Time',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.chocolateBrown,
          ),
        ),
        const SizedBox(height: 12),
        
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.2,
          ),
          itemCount: cookingTimes.length,
          itemBuilder: (context, index) {
            final timeOption = cookingTimes[index];
            final isSelected = _selectedCookingTime == timeOption['label'];
            
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCookingTime = isSelected ? '' : timeOption['label']!;
                });
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.basilGreen
                        : Colors.grey[100]!,
                    width: 2,
                  ),
                  color: isSelected
                      ? AppTheme.basilGreen.withOpacity(0.1)
                      : Colors.white,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _getIconData(timeOption['icon']!),
                      color: isSelected
                          ? AppTheme.basilGreen
                          : Colors.grey[500],
                      size: 24,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timeOption['label']!,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? AppTheme.basilGreen
                            : Colors.grey[500],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSortBySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sort By',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.chocolateBrown,
          ),
        ),
        const SizedBox(height: 12),
        
        ...sortByOptions.map((option) {
          final isSelected = _selectedSortBy == option;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedSortBy = option;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.white,
                border: Border.all(
                  color: Colors.grey[100]!,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    option,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.chocolateBrown,
                    ),
                  ),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.basilGreen
                            : Colors.grey[200]!,
                        width: 2,
                      ),
                    ),
                    child: isSelected
                        ? Center(
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppTheme.basilGreen,
                              ),
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildApplyButton() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(24),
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
        child: ElevatedButton.icon(
          onPressed: _applyFilters,
          icon: Icon(
            Symbols.arrow_forward,
            color: Colors.white,
          ),
          label: Text(
            'Show 142 Recipes',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.mandarinOrange,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 8,
            shadowColor: AppTheme.mandarinOrange.withOpacity(0.3),
          ),
        ),
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'bolt':
        return Symbols.bolt;
      case 'schedule':
        return Symbols.schedule;
      case 'timer':
        return Symbols.timer;
      default:
        return Symbols.schedule;
    }
  }

  void _resetFilters() {
    setState(() {
      _selectedCuisine = '';
      _selectedDietary = '';
      _selectedCookingTime = '';
      _selectedSortBy = 'AI Match Score';
    });
  }

  void _applyFilters() {
    // Apply filters and close modal
    Navigator.of(context).pop({
      'cuisine': _selectedCuisine,
      'dietary': _selectedDietary,
      'cookingTime': _selectedCookingTime,
      'sortBy': _selectedSortBy,
    });
  }
}
