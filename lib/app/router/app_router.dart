import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
import '../widgets/main_navigation.dart';

class AppRouter {
  static GoRouter getRouter(String initialLocation) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/ai-recipe-finder',
          builder: (context, state) => const MainNavigation(
            currentIndex: 0,
            child: AiRecipeFinderPage(),
          ),
        ),
        GoRoute(
          path: '/recipe-library',
          builder: (context, state) => const MainNavigation(
            currentIndex: 1,
            child: RecipeLibraryPage(),
          ),
        ),
        GoRoute(
          path: '/smart-shopping-list',
          builder: (context, state) => const MainNavigation(
            currentIndex: 2,
            child: SmartShoppingListPage(),
          ),
        ),
        GoRoute(
          path: '/user-profile',
          builder: (context, state) => const MainNavigation(
            currentIndex: 3,
            child: UserProfilePage(),
          ),
        ),
        GoRoute(
          path: '/recipe-details/:recipeId',
          builder: (context, state) {
            final recipeId = state.pathParameters['recipeId']!;
            return RecipeDetailsPage(recipeId: recipeId);
          },
        ),
        GoRoute(
          path: '/ai-processing',
          builder: (context, state) => const AiProcessingPage(),
        ),
        GoRoute(
          path: '/ai-processing-with-panda',
          builder: (context, state) => const AiProcessingWithPandaPage(),
        ),
        GoRoute(
          path: '/recipe-result',
          builder: (context, state) => const RecipeResultPage(),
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
}
