import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/recipe_model.dart';
import '../../features/ai_recipe_finder/pages/ai_recipe_finder_page.dart';
import '../../features/recipe_library/pages/recipe_library_page.dart';
import '../../features/recipe_details/pages/recipe_details_page.dart';
import '../../features/user_profile/pages/user_profile_page.dart';
import '../../features/smart_shopping_list/pages/smart_shopping_list_page.dart';
import '../../features/ai_processing/pages/ai_processing_page.dart';
import '../../features/ai_processing/pages/ai_processing_with_panda_page.dart';
import '../../features/recipes/pages/recipe_result_page.dart';
import '../../features/onboarding/pages/welcome_page.dart';
import '../../features/onboarding/pages/ai_analysis_page.dart';
import '../../features/onboarding/pages/recipe_ready_page.dart';
import '../../features/auth/pages/login_page.dart';
import '../../features/auth/pages/register_page.dart';
import '../../features/subscription/pages/premium_subscription_page.dart';
import '../../features/recipes/pages/cooking_mode_page.dart';
import '../widgets/main_navigation.dart';

class AppRouter {
  static GoRouter getRouter(String initialLocation) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        // Shell route for main navigation
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return MainNavigation(navigationShell: navigationShell);
          },
          branches: [
            // Find
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/ai-recipe-finder',
                  pageBuilder: (context, state) => _buildPageWithFade(
                    context,
                    state,
                    const AiRecipeFinderPage(),
                  ),
                ),
              ],
            ),
            // Cookbook (Library)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/recipe-library',
                  pageBuilder: (context, state) => _buildPageWithFade(
                    context,
                    state,
                    const RecipeLibraryPage(),
                  ),
                ),
              ],
            ),
            // Grocery
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/smart-shopping-list',
                  pageBuilder: (context, state) => _buildPageWithFade(
                    context,
                    state,
                    const SmartShoppingListPage(),
                  ),
                ),
              ],
            ),
            // Profile
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/user-profile',
                  pageBuilder: (context, state) => _buildPageWithFade(
                    context,
                    state,
                    const UserProfilePage(),
                  ),
                ),
              ],
            ),
          ],
        ),

        // Non-shell routes
        GoRoute(
          path: '/recipe-details/:recipeId',
          pageBuilder: (context, state) {
            final recipeId = state.pathParameters['recipeId']!;
            return _buildPageWithSlide(context, state, RecipeDetailsPage(recipeId: recipeId));
          },
        ),
        GoRoute(
          path: '/ai-processing',
          pageBuilder: (context, state) {
            final extra = state.extra;
            String? videoUrl;
            String? videoPath;
            
            if (extra is String) {
              videoUrl = extra;
            } else if (extra is Map<String, dynamic>) {
              videoUrl = extra['videoUrl'];
              videoPath = extra['videoPath'];
            }
            
            return _buildPageWithFade(
              context, 
              state, 
              AiProcessingPage(videoUrl: videoUrl, videoPath: videoPath),
            );
          },
        ),
        GoRoute(
          path: '/ai-processing-with-panda',
          pageBuilder: (context, state) => _buildPageWithFade(context, state, const AiProcessingWithPandaPage()),
        ),
        GoRoute(
          path: '/recipe-result',
          pageBuilder: (context, state) {
            final recipe = state.extra as RecipeModel?;
            return _buildPageWithFade(context, state, RecipeResultPage(recipe: recipe));
          },
        ),
        GoRoute(
          path: '/onboarding/welcome',
          builder: (context, state) => const WelcomePage(),
        ),
        GoRoute(
          path: '/onboarding/ai-analysis',
          builder: (context, state) => const AiAnalysisPage(),
        ),
        GoRoute(
          path: '/onboarding/recipe-ready',
          builder: (context, state) => const RecipeReadyPage(),
        ),
        GoRoute(
          path: '/auth/login',
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: '/auth/register',
          builder: (context, state) => const RegisterPage(),
        ),
        GoRoute(
          path: '/subscription/premium',
          builder: (context, state) => const PremiumSubscriptionPage(),
        ),
        GoRoute(
          path: '/cooking-mode',
          pageBuilder: (context, state) {
            final recipe = state.extra as RecipeModel;
            return _buildPageWithFade(context, state, CookingModePage(recipe: recipe));
          },
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Text('Page not found: ${state.uri.toString()}'),
        ),
      ),
    );
  }

  // Backward compatibility - deprecated
  static final GoRouter router = getRouter('/auth/login');

  static CustomTransitionPage _buildPageWithFade(BuildContext context, GoRouterState state, Widget child) {
    return CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  static CustomTransitionPage _buildPageWithSlide(BuildContext context, GoRouterState state, Widget child) {
    return CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;
        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }
}
