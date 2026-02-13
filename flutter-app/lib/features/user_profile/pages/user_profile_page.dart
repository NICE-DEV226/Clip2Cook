import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/gradient_scaffold.dart';
import '../../../app/widgets/glass_card.dart';
import '../../../data/providers/user_provider.dart';
import '../../../services/auth_service.dart';
import '../widgets/profile_header.dart';
import '../widgets/subscription_card.dart';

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
    if (mounted) {
      setState(() {
        _userData = userData;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Column(
                  children: [
                    ProfileHeader(
                      userData: _userData,
                      isLoading: _isLoading,
                      onPhotoUpdated: _loadUserData,
                    ),
                    const SizedBox(height: 32),
                    const SubscriptionCard(),
                    const SizedBox(height: 48),
                    _buildQuickAction(
                      icon: Icons.history_rounded,
                      title: 'Cooking History',
                      onTap: () {},
                    ),
                    const SizedBox(height: 12),
                    _buildQuickAction(
                      icon: Icons.favorite_rounded,
                      title: 'Taste Preferences',
                      onTap: () {},
                    ),
                    const SizedBox(height: 48),
                    _buildSignOutButton(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => context.go('/ai-recipe-finder'),
            child: GlassCard(
              padding: const EdgeInsets.all(10),
              borderRadius: 12,
              child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            ),
          ),
          const Column(
            children: [
              Text(
                'CULINARY RECORDS',
                style: TextStyle(color: Colors.white24, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 2),
              ),
              Text(
                'Chef Profile',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
              ),
            ],
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }

  Widget _buildQuickAction({required IconData icon, required String title, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: 16,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.white.withOpacity(0.2)),
          ],
        ),
      ),
    );
  }

  Widget _buildSignOutButton() {
    return GestureDetector(
      onTap: () async {
        final authService = AuthService();
        await authService.logout();
        if (mounted) context.go('/auth/login');
      },
      child: Center(
        child: Text(
          'LOGOUT ACCESS',
          style: TextStyle(
            color: AppTheme.errorRed.withOpacity(0.6),
            fontWeight: FontWeight.w900,
            fontSize: 12,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}
