import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../../app/theme/app_theme.dart';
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
    
    // Auto-select annual package if available and nothing selected
    if (_selectedPackage == null && offerings?.current != null) {
      final annual = offerings!.current!.annual;
      final monthly = offerings.current!.monthly;
      _selectedPackage = annual ?? monthly ?? (offerings.current!.availablePackages.isNotEmpty ? offerings.current!.availablePackages.first : null);
    }

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            _buildTopBar(),
            
            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Hero Image
                    _buildHeroImage(),
                    
                    // Title
                    _buildTitle(),
                    
                    // Features Grid
                    _buildFeatures(),
                    
                    // Pricing Options
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (offerings?.current != null && offerings!.current!.availablePackages.isNotEmpty)
                      _buildPricingOptions(offerings.current!)
                    else
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text("No offerings available", style: TextStyle(color: AppTheme.chocolateBrown.withOpacity(0.5))),
                      ),
                    
                    // Go Premium Button
                    _buildPremiumButton(),
                    
                    // Restore Purchase Button
                    _buildRestoreButton(),
                    
                    // Terms & Privacy
                    _buildFooter(),
                    
                    const SizedBox(height: 24),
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
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.go('/ai-recipe-finder'),
            child: Icon(
              Symbols.close,
              color: AppTheme.chocolateBrown,
              size: 28,
            ),
          ),
          Expanded(
            child: Text(
              'Panda Chef Premium',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.chocolateBrown,
              ),
            ),
          ),
          const SizedBox(width: 28),
        ],
      ),
    );
  }

  Widget _buildHeroImage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        height: 256,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.mandarinOrange.withOpacity(0.1),
              AppTheme.mandarinOrange.withOpacity(0.05),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Panda Chef Image
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.network(
                'https://lh3.googleusercontent.com/aida-public/AB6AXuDTD_l9IUGVy25LpzfrTvTsrFwxv95UIkK8em4cJXTr41uxNGUQS3gGdFEGN_6Qo7ILpy3w_lJP-r4Qzgtysy8j4yFvsTOMOAmo9GfOYevTK6rjLIzqSeMq9h7h9HvkG0z4YrrNr-XqZY-M6Wxz2xuCIVHeN3zuoZh0hA-bJjm-nSGPQLI4NxyqWlYeAgKtPyPMDtQAmnute94rMS6yWMWPS51PhsdmeltPpwwRGlVMuH09bDI7dHHRkg5UlbvtXzG1COza4cQDHdI',
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (context, error, stackTrace) => Container(color: AppTheme.mandarinOrange.withOpacity(0.1)),
              ),
            ),
            // Gradient Overlay
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.5),
                  ],
                ),
              ),
            ),
            // Badge
            Positioned(
              bottom: 24,
              left: 24,
              child: Row(
                children: [
                  Icon(
                    Symbols.stars,
                    color: Colors.yellow[400],
                    fill: 1,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'EXCLUSIVE ACCESS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        children: [
          Text(
            'Unlock the full potential of Panda Chef',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: AppTheme.chocolateBrown,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Join thousands of smart home chefs',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.chocolateBrown.withOpacity(0.6),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatures() {
    final features = [
      {'icon': Symbols.check_circle, 'text': 'Unlimited Analyses'},
      {'icon': Symbols.check_circle, 'text': 'Smart Grocery Lists'},
      {'icon': Symbols.check_circle, 'text': 'Full History'},
      {'icon': Symbols.check_circle, 'text': 'No Ads'},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 12,
        children: features.map((feature) {
          return Row(
            children: [
              Icon(
                feature['icon'] as IconData,
                color: AppTheme.basilGreen,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  feature['text'] as String,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.chocolateBrown,
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPricingOptions(Offering offering) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Monthly Option
          if (offering.monthly != null)
            _buildPricingCard(
              isSelected: _selectedPackage == offering.monthly,
              title: 'MONTHLY',
              price: offering.monthly!.storeProduct.priceString,
              period: '/ month',
              onTap: () => setState(() => _selectedPackage = offering.monthly),
            ),
          
          if (offering.monthly != null && offering.annual != null)
            const SizedBox(height: 16),
          
          // Yearly Option
          if (offering.annual != null)
            Stack(
              clipBehavior: Clip.none,
              children: [
                _buildPricingCard(
                  isSelected: _selectedPackage == offering.annual,
                  title: 'YEARLY',
                  price: offering.annual!.storeProduct.priceString,
                  period: '/ year',
                  badge: 'BEST VALUE',
                  onTap: () => setState(() => _selectedPackage = offering.annual),
                ),
                // Save Badge
                Positioned(
                  top: -12,
                  right: 24,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.basilGreen,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Text(
                      'SAVE & PROSPER', // Calculated percentage would be better dynamic
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildPricingCard({
    required bool isSelected,
    required String title,
    required String price,
    required String period,
    String? badge,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.mandarinOrange.withOpacity(0.05) : Colors.white,
          border: Border.all(
            color: isSelected ? AppTheme.mandarinOrange : const Color(0xFFE8DACE),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.mandarinOrange.withOpacity(0.15),
                    blurRadius: 25,
                    offset: const Offset(0, 10),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: isSelected ? AppTheme.mandarinOrange : Colors.grey[600],
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.mandarinOrange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            badge,
                            style: TextStyle(
                              color: AppTheme.mandarinOrange,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        price,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.chocolateBrown,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        period,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Radio Button
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppTheme.mandarinOrange : const Color(0xFFE8DACE),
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
                          color: AppTheme.mandarinOrange,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumButton() {
    final isLoading = context.watch<UserProvider>().isLoading;
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
      child: Column(
        children: [
          ElevatedButton(
            onPressed: (_selectedPackage == null || isLoading) 
              ? null 
              : () async {
                  try {
                    await context.read<UserProvider>().purchasePackage(_selectedPackage!);
                    if (mounted) {
                       ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Welcome to Premium!'),
                          backgroundColor: AppTheme.successGreen,
                        ),
                      );
                      context.pop(); // Go back on success
                    }
                  } catch (e) {
                     if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Purchase failed: $e'),
                          backgroundColor: AppTheme.errorRed,
                        ),
                      );
                    }
                  }
                },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.mandarinOrange,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              elevation: 8,
              shadowColor: AppTheme.mandarinOrange.withOpacity(0.4),
            ),
            child: isLoading 
              ? const CircularProgressIndicator(color: Colors.white)
              : Text(
                  'Go Premium',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    letterSpacing: 0.5,
                  ),
                ),
          ),
          const SizedBox(height: 16),
          Text(
            'Cancel anytime. Secure payment via Store.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.chocolateBrown.withOpacity(0.6),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRestoreButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: TextButton(
        onPressed: () async {
          await context.read<UserProvider>().restorePurchases();
          if (mounted) {
             ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Purchases restored check your status.'),
              ),
            );
          }
        },
        child: Text(
          'Restore Purchase',
          style: TextStyle(
            color: AppTheme.chocolateBrown,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            decoration: TextDecoration.underline,
            decorationColor: AppTheme.chocolateBrown.withOpacity(0.2),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextButton(
            onPressed: () {},
            child: Text(
              'TERMS',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: AppTheme.chocolateBrown.withOpacity(0.4),
              ),
            ),
          ),
          Text(
            ' • ',
            style: TextStyle(
              color: AppTheme.chocolateBrown.withOpacity(0.4),
            ),
          ),
          TextButton(
            onPressed: () {},
            child: Text(
              'PRIVACY',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: AppTheme.chocolateBrown.withOpacity(0.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
