import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'app/router/app_router.dart';
import 'app/theme/app_theme.dart';
import 'data/providers/recipe_provider.dart';
import 'data/providers/shopping_list_provider.dart';
import 'data/providers/user_provider.dart';
import 'services/auth_service.dart';

import 'services/revenuecat_service.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/api_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await Supabase.initialize(
    url: ApiConfig.supabaseUrl,
    anonKey: ApiConfig.supabaseAnonKey,
  );

  await initializeRevenueCat();
  runApp(const StitchAIRecipeFinder());
}

class StitchAIRecipeFinder extends StatelessWidget {
  const StitchAIRecipeFinder({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _determineInitialRoute(),
      builder: (context, snapshot) {
        // Show loading while determining route
        if (!snapshot.hasData) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.system,
            home: const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }

        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => RecipeProvider()),
            ChangeNotifierProvider(create: (_) => ShoppingListProvider()),
            ChangeNotifierProvider(create: (_) => UserProvider()),
          ],
          child: MaterialApp.router(
            title: 'Clip2Cook',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.system,
            routerConfig: AppRouter.getRouter(snapshot.data!),
          ),
        );
      },
    );
  }

  Future<String> _determineInitialRoute() async {
    final authService = AuthService();
    
    // Check if this is the first launch
    final isFirstLaunch = await authService.isFirstLaunch();
    if (isFirstLaunch) {
      return '/onboarding/welcome';
    }

    // Check if user is logged in
    final isLoggedIn = await authService.isLoggedIn();
    if (isLoggedIn) {
      return '/ai-recipe-finder';
    }

    // Default to login page
    return '/auth/login';
  }
}
