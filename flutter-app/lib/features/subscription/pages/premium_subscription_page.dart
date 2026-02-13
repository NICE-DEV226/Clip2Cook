import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/gradient_scaffold.dart';
import '../../../app/widgets/glass_card.dart';
import '../../../data/providers/user_provider.dart';

class PremiumSubscriptionPage extends StatefulWidget {
  const PremiumSubscriptionPage({super.key});

  @override
  State<PremiumSubscriptionPage> createState() => _PremiumSubscriptionPageState();
}

class _PremiumSubscriptionPageState extends State<PremiumSubscriptionPage> {
  Package? _selectedPackage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadOfferings();
    });
  }

  Future<void> _loadOfferings() async {
    setState(() => _isLoading = true);
    await context.read<UserProvider>().fetchOfferings();
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final offerings = userProvider.offerings;
    
    if (_selectedPackage == null && offerings?.current != null) {
      final annual = offerings!.current!.annual;
      final monthly = offerings.current!.monthly;
      _selectedPackage = annual ?? monthly ?? (offerings.current!.availablePackages.isNotEmpty ? offerings.current!.availablePackages.first : null);
    }

    return GradientScaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Column(
                  children: [
                    _buildHeroHeader(),
                    const SizedBox(height: 32),
                    _buildFeaturesList(),
                    const SizedBox(height: 40),
                    if (_isLoading)
                      const Center(child: CircularProgressIndicator(color: AppTheme.mandarinOrange))
                    else if (offerings != null && offerings.current != null)
                      _buildPricingOptions(offerings.current!)
                    else
                      _buildNoOfferings(),
                    const SizedBox(height: 40),
                    _buildPurchaseButton(),
                    _buildFooterActions(),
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

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: GlassCard(
              padding: const EdgeInsets.all(10),
              borderRadius: 12,
              child: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
            ),
          ),
          const Text(
            'GO PREMIUM',
            style: TextStyle(color: Colors.white24, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 2),
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }

  Widget _buildHeroHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.mandarinOrange.withOpacity(0.1),
            border: Border.all(color: AppTheme.mandarinOrange.withOpacity(0.2)),
          ),
          child: const Icon(Icons.stars_rounded, color: AppTheme.mandarinOrange, size: 48),
        ),
        const SizedBox(height: 24),
        const Text(
          'Master Your Kitchen',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1),
        ),
        const SizedBox(height: 8),
        Text(
          'Unlock the complete suite of culinary AI tools\nand elevate your cooking game.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white.withOpacity(0.4), height: 1.5, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildFeaturesList() {
    final features = [
      {'icon': Icons.bolt_rounded, 'title': 'Unlimited AI Analysis', 'desc': 'Break down any recipe link instantly.'},
      {'icon': Icons.shopping_basket_rounded, 'title': 'Smart Grocery Sync', 'desc': 'Auto-category ingredients list.'},
      {'icon': Icons.history_rounded, 'title': 'Cloud Recipe Vault', 'desc': 'Never lose your filtered discoveries.'},
      {'icon': Icons.ads_click_rounded, 'title': 'Ad-Free Experience', 'desc': 'Focus entirely on the craft.'},
    ];

    return Column(
      children: features.map((f) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Row(
          children: [
            GlassCard(
              padding: const EdgeInsets.all(12),
              borderRadius: 14,
              baseColor: AppTheme.mandarinOrange.withOpacity(0.1),
              child: Icon(f['icon'] as IconData, color: AppTheme.mandarinOrange, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(f['title'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                  Text(f['desc'] as String, style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildPricingOptions(Offering offering) {
    return Column(
      children: offering.availablePackages.map((package) {
        final isSelected = _selectedPackage == package;
        final isAnnual = package.packageType == PackageType.annual;
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: GestureDetector(
            onTap: () => setState(() => _selectedPackage = package),
            child: GlassCard(
              padding: const EdgeInsets.all(20),
              borderRadius: 24,
              border: isSelected ? Border.all(color: AppTheme.mandarinOrange, width: 2) : Border.all(color: Colors.white10),
              baseColor: isSelected ? AppTheme.mandarinOrange.withOpacity(0.05) : null,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              isAnnual ? 'ANNUAL PLAN' : 'MONTHLY PLAN',
                              style: TextStyle(
                                color: isSelected ? AppTheme.mandarinOrange : Colors.white24,
                                fontWeight: FontWeight.w900,
                                fontSize: 10,
                                letterSpacing: 1,
                              ),
                            ),
                            if (isAnnual) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: AppTheme.basilGreen, borderRadius: BorderRadius.circular(4)),
                                child: const Text('SAVE 40%', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900)),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          package.storeProduct.priceString,
                          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
                        ),
                        Text(
                          isAnnual ? 'then ${package.storeProduct.priceString}/year' : 'billed monthly',
                          style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  _buildRadioButton(isSelected),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRadioButton(bool isSelected) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: isSelected ? AppTheme.mandarinOrange : Colors.white12, width: 2),
      ),
      child: isSelected
          ? Center(
              child: Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.mandarinOrange),
              ),
            )
          : null,
    );
  }

  Widget _buildPurchaseButton() {
    final isLoading = context.watch<UserProvider>().isLoading;
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.mandarinOrange.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: (_selectedPackage == null || isLoading) ? null : _handlePurchase,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.mandarinOrange,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 0,
        ),
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text(
                'ACTIVATE PREMIUM',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1),
              ),
      ),
    );
  }

  Future<void> _handlePurchase() async {
    try {
      await context.read<UserProvider>().purchasePackage(_selectedPackage!);
      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Welcome to Premium!'), backgroundColor: AppTheme.basilGreen),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Purchase failed: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    }
  }

  Widget _buildFooterActions() {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => context.read<UserProvider>().restorePurchases(),
            child: Text(
              'Restore Purchase',
              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12, decoration: TextDecoration.underline),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _footerText('TERMS'),
              const SizedBox(width: 16),
              _footerText('PRIVACY'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _footerText(String text) {
    return Text(
      text,
      style: TextStyle(color: Colors.white.withOpacity(0.2), fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1),
    );
  }

  Widget _buildNoOfferings() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Text(
        "No subscription options available at this time.",
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white.withOpacity(0.3)),
      ),
    );
  }
}
