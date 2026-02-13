import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../../services/user_api.dart';
import '../../services/auth_service.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String avatarUrl;
  final bool isVerified;
  final String planType;
  final int aiRecipesGenerated;
  final int maxAiRecipes;
  final List<String> dietaryPreferences;
  final bool notificationsEnabled;
  final String language;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarUrl,
    this.isVerified = false,
    this.planType = 'Free',
    this.aiRecipesGenerated = 0,
    this.maxAiRecipes = 5,
    this.dietaryPreferences = const [],
    this.notificationsEnabled = true,
    this.language = 'English',
  });

  double get aiRecipesProgress => aiRecipesGenerated / maxAiRecipes;

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarUrl,
    bool? isVerified,
    String? planType,
    int? aiRecipesGenerated,
    int? maxAiRecipes,
    List<String>? dietaryPreferences,
    bool? notificationsEnabled,
    String? language,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isVerified: isVerified ?? this.isVerified,
      planType: planType ?? this.planType,
      aiRecipesGenerated: aiRecipesGenerated ?? this.aiRecipesGenerated,
      maxAiRecipes: maxAiRecipes ?? this.maxAiRecipes,
      dietaryPreferences: dietaryPreferences ?? this.dietaryPreferences,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      language: language ?? this.language,
    );
  }
}

class UserProvider extends ChangeNotifier {
  UserModel _user;
  Offerings? _offerings;

  UserProvider()
      : _user = UserModel(
          id: '1',
          name: 'Alex Chen',
          email: 'alex.chen@cookai.io',
          avatarUrl: 'https://picsum.photos/seed/avatar/200/200.jpg',
          isVerified: true,
          planType: 'Free', // Default to Free
          aiRecipesGenerated: 5,
          maxAiRecipes: 5, // Default for Free
          dietaryPreferences: ['Vegetarian'],
          notificationsEnabled: true,
          language: 'English',
        ) {
    _initRevenueCatListener();
  }

  bool _isLoading = false;
  String? _error;

  UserModel get user => _user;
  Offerings? get offerings => _offerings;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isPremium => _user.planType == 'Pro';

  void _initRevenueCatListener() {
    Purchases.addCustomerInfoUpdateListener((customerInfo) {
      _updateSubscriptionStatus(customerInfo);
    });
    _checkSubscriptionStatus();
  }

  Future<void> _checkSubscriptionStatus() async {
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      _updateSubscriptionStatus(customerInfo);
    } catch (e) {
      print("Error checking subscription status: $e");
    }
  }

  void _updateSubscriptionStatus(CustomerInfo customerInfo) {
    final entitlement = customerInfo.entitlements.all["premium"];
    final isPro = entitlement?.isActive ?? false;
    
    // Sync with backend
    String? expirationString = entitlement?.expirationDate;
    DateTime? expirationDate;
    if (expirationString != null) {
      expirationDate = DateTime.tryParse(expirationString);
    }
    _syncSubscriptionWithBackend(isPro, expirationDate);
    
    if (isPro && _user.planType != 'Pro') {
      _user = _user.copyWith(
        planType: 'Pro',
        maxAiRecipes: 100, // Pro limit
      );
      notifyListeners();
    } else if (!isPro && _user.planType == 'Pro') {
       _user = _user.copyWith(
        planType: 'Free',
        maxAiRecipes: 5, // Free limit
      );
      notifyListeners();
    }
  }

  Future<void> _syncSubscriptionWithBackend(bool isPremium, DateTime? expireAt) async {
    try {
      final token = await AuthService().getToken();
      if (token != null) {
        await UserApi.updateSubscriptionStatus(
          authToken: token,
          isPremium: isPremium,
          expireAt: expireAt,
        );
      }
    } catch (e) {
      print("Error syncing subscription: $e");
    }
  }

  Future<void> fetchOfferings() async {
    try {
      _offerings = await Purchases.getOfferings();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> purchasePackage(Package package) async {
    _setLoading(true);
    try {
      final customerInfo = await Purchases.purchasePackage(package);
      _updateSubscriptionStatus(customerInfo);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> restorePurchases() async {
    _setLoading(true);
    try {
      final customerInfo = await Purchases.restorePurchases();
      _updateSubscriptionStatus(customerInfo);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? avatarUrl,
  }) async {
    _setLoading(true);
    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));
      
      _user = _user.copyWith(
        name: name,
        email: email,
        avatarUrl: avatarUrl,
      );
      
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void toggleDietaryPreference(String preference) {
    final preferences = List<String>.from(_user.dietaryPreferences);
    
    if (preferences.contains(preference)) {
      preferences.remove(preference);
    } else {
      preferences.add(preference);
    }
    
    _user = _user.copyWith(dietaryPreferences: preferences);
    notifyListeners();
  }

  void toggleNotifications() {
    _user = _user.copyWith(notificationsEnabled: !_user.notificationsEnabled);
    notifyListeners();
  }

  void updateLanguage(String language) {
    _user = _user.copyWith(language: language);
    notifyListeners();
  }

  void incrementAiRecipesGenerated() {
    if (_user.aiRecipesGenerated < _user.maxAiRecipes) {
      _user = _user.copyWith(aiRecipesGenerated: _user.aiRecipesGenerated + 1);
      notifyListeners();
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
