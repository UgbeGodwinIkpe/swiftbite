
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/food_model.dart';

class CartProvider extends ChangeNotifier {
  static const String _storageKey = 'swiftbite_cart';

  final Map<String, Food> _products = {};
  final Map<String, int> _items = {};

  String? _restaurantName;
  String? _deliveryTime;
  String? _restaurantId;

  String? get restaurantName => _restaurantName;
  String? get deliveryTime => _deliveryTime;
  String? get restaurantId => _restaurantId;

  Map<String, int> get items => Map.unmodifiable(_items);

  int get itemCount =>
      _items.values.fold(0, (sum, quantity) => sum + quantity);

  double get totalPrice {
    double total = 0;

    _items.forEach((id, quantity) {
      total += _products[id]!.price * quantity;
    });

    return total;
  }

  // Restore saved cart when the app starts.
  Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCart = prefs.getString(_storageKey);

    if (savedCart == null) return;

    try {
      final decoded = jsonDecode(savedCart) as Map<String, dynamic>;

      _restaurantName = decoded['restaurantName'] as String?;
      _deliveryTime = decoded['deliveryTime'] as String?;
      _restaurantId = decoded['restaurantId'] as String?;

      // Supports carts saved using the previous format too.
      final savedItems = decoded['items'] is Map
          ? Map<String, dynamic>.from(decoded['items'])
          : decoded;

      _items.clear();
      _products.clear();

      savedItems.forEach((id, value) {
        final item = Map<String, dynamic>.from(value);

        final food = Food.fromJson(
          Map<String, dynamic>.from(item['food']),
        );

        final quantity = item['quantity'] as int;

        if (quantity > 0) {
          _products[id] = food;
          _items[id] = quantity;
        }
      });

      notifyListeners();
    } catch (e) {
      await prefs.remove(_storageKey);
    }
  }

  // Save current cart to local storage.
  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();

    final Map<String, dynamic> cartData = {};

    _items.forEach((id, quantity) {
      cartData[id] = {
        'food': _products[id]!.toJson(),
        'quantity': quantity,
      };
    });

    final savedData = {
      'restaurantId': _restaurantId,
      'restaurantName': _restaurantName,
      'deliveryTime': _deliveryTime,
      'items': cartData,
    };

    await prefs.setString(_storageKey, jsonEncode(savedData));
  }

  
bool addItem(
    Food food, {
    required String restaurantId,
    required String restaurantName,
    required String deliveryTime,
  }) {
    // Prevent adding food from a different restaurant.
    if (_restaurantName != null &&
        _restaurantName != restaurantName &&
        _items.isNotEmpty) {
      return false;
    }

    _restaurantName = restaurantName;
    _deliveryTime = deliveryTime;
    _restaurantId = restaurantId;

    _products[food.id] = food;
    _items[food.id] = (_items[food.id] ?? 0) + 1;

    notifyListeners();
    _saveCart();

    return true;
  }


  void removeItem(String id) {
    if (!_items.containsKey(id)) return;

    if (_items[id] == 1) {
      _items.remove(id);
      _products.remove(id);
    } else {
      _items[id] = _items[id]! - 1;
    }

    notifyListeners();
    _saveCart();
  }

  void removeAllOfItem(String id) {
    if (!_items.containsKey(id)) return;

    _items.remove(id);
    _products.remove(id);

    notifyListeners();
    _saveCart();
  }

  Future<void> clearCart() async {
    _items.clear();
    _products.clear();
    _restaurantId = null;
    _restaurantName = null;
    _deliveryTime = null;

    notifyListeners();
    await _saveCart();
  }

  Food? getFood(String id) => _products[id];
}
