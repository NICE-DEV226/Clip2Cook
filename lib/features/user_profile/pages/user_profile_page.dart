import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_theme.dart';
import '../../../data/providers/user_provider.dart';
import '../widgets/profile_header.dart';
import '../widgets/subscription_card.dart';
import '../widgets/dietary_preferences.dart';
import '../widgets/settings_list.dart';

import '../../../services/auth_service.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final authService = AuthService();
    final userData = await authService.getUserData();
    setState(() {
      _userData = userData;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header
              _buildHeader(context),
              
              // Profile Header
              ProfileHeader(
                userData: _userData,
                isLoading: _isLoading,
                onPhotoUpdated: _loadUserData,
              ),
              
              // Subscription Card
              const SubscriptionCard(),
              
              const SizedBox(height: 24),
              
              // Sign Out Button
              _buildSignOutButton(context),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? AppTheme.offWhite
            : const Color(0xFF2A1F18),
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).brightness == Brightness.light
                ? AppTheme.chocolateBrown.withOpacity(0.05)
                : Colors.grey.withOpacity(0.2),
          ),
        ),
      ),
      child: Row(
        children: [
          // Back Button
          IconButton(
            onPressed: () => context.go('/ai-recipe-finder'),
            icon: Icon(
              Symbols.arrow_back_ios,
              color: Theme.of(context).brightness == Brightness.light
                  ? AppTheme.chocolateBrown
                  : Colors.white,
            ),
          ),
          
          // Title
          Expanded(
            child: Center(
              child: Text(
                'Profile',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          
          // Settings Button (Removed)
          const SizedBox(width: 48), // Spacer to balance title
        ],
      ),
    );
  }

  Widget _buildSignOutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: ElevatedButton.icon(
        onPressed: () async {
          // Properly logout user
          final authService = AuthService();
          await authService.logout();
          if (mounted) {
            context.go('/auth/login');
          }
        },
        icon: Icon(
          Symbols.logout,
          color: AppTheme.chocolateBrown,
        ),
        label: Text(
          'Sign Out',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppTheme.chocolateBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).brightness == Brightness.light
              ? Colors.grey[100]
              : const Color(0xFF2A1F18),
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}
