import 'package:flutter/foundation.dart';

class ShoppingItem {
  final String id;
  final String name;
  final String quantity;
  final String category;
  final String source;
  bool isChecked;

  ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.category,
    this.source = '',
    this.isChecked = false,
  });

  ShoppingItem copyWith({
    String? id,
    String? name,
    String? quantity,
    String? category,
    String? source,
    bool? isChecked,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      category: category ?? this.category,
      source: source ?? this.source,
      isChecked: isChecked ?? this.isChecked,
    );
  }
}

class ShoppingListProvider extends ChangeNotifier {
  List<ShoppingItem> _items = [];
  bool _isLoading = false;
  String? _error;

  List<ShoppingItem> get items => _items;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Map<String, List<ShoppingItem>> get itemsByCategory {
    final Map<String, List<ShoppingItem>> categorized = {};
    for (final item in _items) {
      if (!categorized.containsKey(item.category)) {
        categorized[item.category] = [];
      }
      categorized[item.category]!.add(item);
    }
    return categorized;
  }

  Map<String, List<ShoppingItem>> get itemsByRecipe {
    final Map<String, List<ShoppingItem>> grouped = {};
    for (final item in _items) {
      final key = item.source.isNotEmpty ? item.source : 'Miscellaneous';
      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(item);
    }
    return grouped;
  }

  List<ShoppingItem> get uncheckedItems => _items.where((item) => !item.isChecked).toList();
  List<ShoppingItem> get checkedItems => _items.where((item) => item.isChecked).toList();

  ShoppingListProvider() {
    // Empty initial list
  }

  // void _initializeMockData() { ... }

  void toggleItemCheck(String itemId) {
    final itemIndex = _items.indexWhere((item) => item.id == itemId);
    if (itemIndex != -1) {
      _items[itemIndex] = _items[itemIndex].copyWith(isChecked: !_items[itemIndex].isChecked);
      notifyListeners();
    }
  }

  void addItem({
    required String name,
    required String quantity,
    required String category,
    String source = '',
  }) {
    final newItem = ShoppingItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      quantity: quantity,
      category: category,
      source: source,
    );
    _items.add(newItem);
    notifyListeners();
  }

  void removeItem(String itemId) {
    _items.removeWhere((item) => item.id == itemId);
    notifyListeners();
  }

  void removeRecipe(String recipeName) {
    _items.removeWhere((item) => 
      (item.source.isNotEmpty ? item.source : 'Miscellaneous') == recipeName
    );
    notifyListeners();
  }

  void updateItem({
    required String itemId,
    String? name,
    String? quantity,
    String? category,
    String? source,
  }) {
    final itemIndex = _items.indexWhere((item) => item.id == itemId);
    if (itemIndex != -1) {
      _items[itemIndex] = _items[itemIndex].copyWith(
        name: name,
        quantity: quantity,
        category: category,
        source: source,
      );
      notifyListeners();
    }
  }

  void clearCheckedItems() {
    _items.removeWhere((item) => item.isChecked);
    notifyListeners();
  }

  void uncheckAllItems() {
    for (int i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isChecked: false);
    }
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
