import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_theme.dart';
import '../../../data/providers/user_provider.dart';

class SubscriptionCard extends StatelessWidget {
  const SubscriptionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final user = userProvider.user;
        
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Theme.of(context).brightness == Brightness.light
                ? Colors.white
                : const Color(0xFF2A1F18),
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.grey[100]!
                  : Colors.grey[800]!,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.chocolateBrown.withOpacity(0.06),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Plan Info
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Plan Status
                    Row(
                      children: [
                        Icon(
                          Symbols.workspace_premium,
                          color: AppTheme.successGreen,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${user.planType} Plan',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          ' Active',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppTheme.successGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Usage Info
                    Text(
                      '${user.aiRecipesGenerated} of ${user.maxAiRecipes} AI recipes generated',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).brightness == Brightness.light
                            ? AppTheme.chocolateBrown.withOpacity(0.6)
                            : Colors.grey[400],
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Progress Bar
                    Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.light
                            ? Colors.grey[100]
                            : Colors.grey[700],
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: user.aiRecipesProgress,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppTheme.successGreen,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Manage Plan Button
                    ElevatedButton(
                      onPressed: () {
                        // Navigate to premium subscription page
                        context.go('/subscription/premium');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryLight,
                        foregroundColor: AppTheme.mandarinOrange,
                        minimumSize: const Size(140, 40),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Manage Plan',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.mandarinOrange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Status Icon
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.successGreen,
                      Color(0xFF4ADE80),
                    ],
                  ),
                ),
                child: Icon(
                  Symbols.check_circle,
                  color: Colors.white.withOpacity(0.5),
                  size: 48,
                  fill: 1,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
