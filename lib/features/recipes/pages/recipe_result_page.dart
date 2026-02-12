import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../app/theme/app_theme.dart';

class RecipeResultPage extends StatefulWidget {
  const RecipeResultPage({super.key});

  @override
  State<RecipeResultPage> createState() => _RecipeResultPageState();
}

class _RecipeResultPageState extends State<RecipeResultPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      body: Column(
        children: [
          const SizedBox(height: 48),
          
          // Recipe Header with Image
          _buildRecipeHeader(),
          
          // Recipe Title and Metadata
          _buildRecipeInfo(),
          
          // Tabs
          _buildTabs(),
          
          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildIngredientsTab(),
                _buildStepsTab(),
              ],
            ),
          ),
          
          // Add to Shopping List Button
          _buildActionButton(),
        ],
      ),
    );
  }

  Widget _buildRecipeHeader() {
    return Stack(
      children: [
        // Recipe Image
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Image.network(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuAWSSaff4u73iVRCYpzM_iKSLUw_QF4S3xOXmHntStMWa9W37TITcmBDpIOWPPHV8PxEkgrzSF8tOSBdFRHX59N69LPIHJFC5nBwem_4yP6SecwVvB0XR4AGNfV71uJGk8nKfSfw_wF4wrV5i4jEvjpAS3R7EWSt4ZiAde5-rnU1MwTROgbPyzQQ7jV7g1iUqBDS5cZjw6HhztX43Au8-hBun22CcV6rkWNlX-fb_n9fHBzNrGuhR6ZY1TpAGwVCjEaVJUjmSvwXCw',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              
              // Panda Chef Avatar
              Positioned(
                bottom: -24,
                left: 0,
                right: 0,
                child: Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.offWhite,
                            width: 4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.network(
                            'https://lh3.googleusercontent.com/aida-public/AB6AXuDO--GwqSRelQ-0h1BiCxVHS7nfUX-jdt3mlPUHQ-BhVQt1KBlMxK09Zi2gxNEiBXJlNMjxWJW0CUs75L4IhEB-EKjfQr4ve2ZLEVjhB4sgFKGp_0QzkwRa28RuP_-xSmOIaclT9jKni-T0fqaid-j6AUYapXFZ3vOX8Xq18JEmwH6BaOaVUCldKfv6kC1u0nBwKXBSOJR27_H-emdP9C9spbQwTB2PiiMIDXO7Hf6z71n_ZMbiFZBVzWaTgKhzLPcBshXrZTjmOt8',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: -2,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Symbols.thumb_up,
                            color: Colors.white,
                            size: 14,
                            fill: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // Top Action Buttons
        Positioned(
          top: 16,
          left: 24,
          right: 24,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildIconButton(Icons.arrow_back_ios_new, () => context.go('/ai-recipe-finder')),
              Row(
                children: [
                  _buildIconButton(
                    _isFavorite ? Icons.favorite : Icons.favorite_border,
                    () => setState(() => _isFavorite = !_isFavorite),
                    color: _isFavorite ? Colors.red : null,
                  ),
                  const SizedBox(width: 8),
                  _buildIconButton(Icons.share, () {}),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onTap, {Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
            ),
          ],
        ),
        child: Icon(
          icon,
          color: color ?? AppTheme.chocolateBrown,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildRecipeInfo() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      child: Column(
        children: [
          Text(
            'Creamy Wild Mushroom & Truffle Pasta',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppTheme.chocolateBrown,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildMetadataChip(Symbols.schedule, 'Prep: 10m'),
              const SizedBox(width: 16),
              _buildMetadataChip(Symbols.cooking, 'Cook: 20m'),
              const SizedBox(width: 16),
              _buildMetadataChip(Symbols.signal_cellular_alt, 'Easy'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataChip(IconData icon, String label) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppTheme.mandarinOrange,
          size: 20,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.chocolateBrown.withOpacity(0.7),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppTheme.chocolateBrown.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: AppTheme.mandarinOrange,
        unselectedLabelColor: AppTheme.chocolateBrown.withOpacity(0.4),
        labelStyle: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
        indicatorColor: AppTheme.mandarinOrange,
        indicatorWeight: 3,
        tabs: const [
          Tab(text: 'INGREDIENTS'),
          Tab(text: 'STEPS'),
        ],
      ),
    );
  }

  Widget _buildIngredientsTab() {
    final ingredients = [
      {'name': 'Tagliatelle Pasta', 'amount': '250g'},
      {'name': 'Mixed Wild Mushrooms', 'amount': '400g'},
      {'name': 'Heavy Cream', 'amount': '200ml'},
      {'name': 'Parmesan Cheese', 'amount': '50g'},
      {'name': 'Truffle Oil', 'amount': '1 tsp'},
      {'name': 'Garlic Cloves', 'amount': '3'},
      {'name': 'Fresh Thyme', 'amount': '2 sprigs'},
      {'name': 'Butter', 'amount': '2 tbsp'},
      {'name': 'Salt & Pepper', 'amount': 'To taste'},
    ];

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 120),
      itemCount: ingredients.length,
      itemBuilder: (context, index) {
        final ingredient = ingredients[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppTheme.mandarinOrange,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  ingredient['name']!,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppTheme.chocolateBrown,
                  ),
                ),
              ),
              Text(
                ingredient['amount']!,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.chocolateBrown.withOpacity(0.5),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStepsTab() {
    final steps = [
      'Bring a large pot of salted water to boil. Cook tagliatelle according to package instructions until al dente.',
      'Clean and slice the wild mushrooms. Mince the garlic cloves.',
      'In a large pan, melt butter over medium-high heat. Add mushrooms and cook until golden brown, about 5-7 minutes.',
      'Add minced garlic and thyme, cook for 1 minute until fragrant.',
      'Pour in heavy cream and bring to a gentle simmer. Cook for 3-4 minutes until slightly thickened.',
      'Add drained pasta to the sauce. Toss well to coat.',
      'Stir in grated Parmesan cheese. Season with salt and pepper to taste.',
      'Drizzle with truffle oil just before serving. Garnish with extra Parmesan if desired.',
    ];

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 120),
      itemCount: steps.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.mandarinOrange.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.mandarinOrange,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.mandarinOrange,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    steps[index],
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.chocolateBrown,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionButton() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.offWhite.withOpacity(0),
            AppTheme.offWhite,
          ],
        ),
      ),
      child: ElevatedButton(
        onPressed: () {
          // TODO: Add to shopping list
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Added to shopping list!'),
              backgroundColor: AppTheme.basilGreen,
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.mandarinOrange,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
          shadowColor: AppTheme.mandarinOrange.withOpacity(0.4),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Symbols.shopping_cart,
              fill: 1,
            ),
            const SizedBox(width: 8),
            Text(
              'Add to Shopping List',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
