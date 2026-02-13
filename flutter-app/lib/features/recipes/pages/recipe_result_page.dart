import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/gradient_scaffold.dart';
import '../../../app/widgets/glass_card.dart';
import '../../../data/models/recipe_model.dart';

class RecipeResultPage extends StatefulWidget {
  final RecipeModel? recipe;

  const RecipeResultPage({super.key, this.recipe});

  @override
  State<RecipeResultPage> createState() => _RecipeResultPageState();
}

class _RecipeResultPageState extends State<RecipeResultPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isFavorite = false;
  final Set<int> _checkedIngredients = {};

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
    final recipe = widget.recipe;
    final imageUrl = recipe?.imageUrl ?? 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?q=80&w=1000&auto=format&fit=crop';

    return GradientScaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 400,
              pinned: true,
              stretch: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: _buildCircleButton(
                icon: Icons.arrow_back_ios_new,
                onPressed: () => context.go('/ai-recipe-finder'),
              ),
              actions: [
                _buildCircleButton(
                  icon: _isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: _isFavorite ? Colors.red : Colors.white,
                  onPressed: () => setState(() => _isFavorite = !_isFavorite),
                ),
                const SizedBox(width: 8),
              ],
              flexibleSpace: FlexibleSpaceBar(
                stretchModes: const [StretchMode.zoomBackground, StretchMode.blurBackground],
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(imageUrl, fit: BoxFit.cover),
                    // Glassy Overlay at bottom
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 160,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.8),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 30,
                      left: 24,
                      right: 24,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.mandarinOrange,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'AI GENERATED',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            recipe?.title ?? 'Gourmet Selection',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              _buildInfoTag(Icons.timer_outlined, '${recipe?.cookTime ?? 25} MIN'),
                              const SizedBox(width: 12),
                              _buildInfoTag(Icons.restaurant_menu_outlined, recipe?.difficulty.toUpperCase() ?? 'MEDIUM'),
                              const SizedBox(width: 12),
                              _buildInfoTag(Icons.local_fire_department_outlined, '450 KCAL'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                TabBar(
                  controller: _tabController,
                  indicatorColor: AppTheme.mandarinOrange,
                  indicatorSize: TabBarIndicatorSize.label,
                  dividerColor: Colors.transparent,
                  labelColor: AppTheme.mandarinOrange,
                  unselectedLabelColor: Colors.white54,
                  labelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1),
                  tabs: const [
                    Tab(text: 'INGREDIENTS'),
                    Tab(text: 'INSTRUCTIONS'),
                  ],
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildIngredientsTab(recipe?.ingredients ?? []),
            _buildInstructionsTab(recipe?.instructions ?? []),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomActions(recipe),
    );
  }

  Widget _buildCircleButton({required IconData icon, required VoidCallback onPressed, Color color = Colors.white}) {
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black26,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white12),
      ),
      child: IconButton(
        icon: Icon(icon, color: color, size: 20),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildInfoTag(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.mandarinOrange, size: 16),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildIngredientsTab(List<String> ingredients) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
      itemCount: ingredients.length,
      itemBuilder: (context, index) {
        final isChecked = _checkedIngredients.contains(index);
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GestureDetector(
            onTap: () => setState(() {
              if (isChecked) {
                _checkedIngredients.remove(index);
              } else {
                _checkedIngredients.add(index);
              }
            }),
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              opacity: isChecked ? 0.1 : 0.3,
              borderRadius: 16,
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: isChecked ? AppTheme.basilGreen : Colors.white10,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: isChecked ? AppTheme.basilGreen : Colors.white24),
                    ),
                    child: isChecked ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      ingredients[index],
                      style: TextStyle(
                        color: isChecked ? Colors.white38 : Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        decoration: isChecked ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInstructionsTab(List<String> steps) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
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
                  color: AppTheme.mandarinOrange.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.mandarinOrange.withOpacity(0.3)),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(color: AppTheme.mandarinOrange, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      steps[index],
                      style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.6),
                    ),
                    if (index < steps.length - 1) ...[
                      const SizedBox(height: 24),
                      Divider(color: Colors.white.withOpacity(0.05)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomActions(RecipeModel? recipe) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  if (recipe != null) {
                    context.push('/cooking-mode', extra: recipe);
                  }
                },
                icon: const Icon(Icons.play_circle_filled_rounded),
                label: const Text('START COOKING'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.mandarinOrange,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 64),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 8,
                  shadowColor: AppTheme.mandarinOrange.withOpacity(0.4),
                  textStyle: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height + 20;
  @override
  double get maxExtent => _tabBar.preferredSize.height + 20;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return GlassCard(
      borderRadius: 0,
      blur: 20,
      opacity: 0.8,
      child: Center(child: _tabBar),
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
