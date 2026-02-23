import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';

class CartProvider extends ChangeNotifier {
  List<CartItem> _items = [];
  static const String _cartKey = 'cart_items';

  List<CartItem> get items => _items;

  int get itemCount => _items.fold(0, (total, item) => total + item.quantity);

  double get totalAmount => _items.fold(0.0, (total, item) => total + item.totalPrice);

  bool get isEmpty => _items.isEmpty;

  bool get isNotEmpty => _items.isNotEmpty;

  // Initialize cart from shared preferences
  Future<void> loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartData = prefs.getString(_cartKey);
      
      if (cartData != null) {
        final List<dynamic> decodedData = json.decode(cartData);
        _items = decodedData.map((item) => CartItem.fromJson(item)).toList();
        notifyListeners();
      }
    } catch (e) {
      print('Error loading cart: $e');
      _items = [];
    }
  }

  // Save cart to shared preferences
  Future<void> _saveCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartData = json.encode(_items.map((item) => item.toJson()).toList());
      await prefs.setString(_cartKey, cartData);
    } catch (e) {
      print('Error saving cart: $e');
    }
  }

  // Add item to cart
  void addItem({
    required String id,
    required String name,
    required String description,
    required String imageUrl,
    required double price,
  }) {
    final existingIndex = _items.indexWhere((item) => item.id == id);
    
    if (existingIndex >= 0) {
      // Item already exists, increase quantity
      _items[existingIndex].quantity += 1;
    } else {
      // Add new item
      _items.add(CartItem(
        id: id,
        name: name,
        description: description,
        imageUrl: imageUrl,
        price: price,
        quantity: 1,
      ));
    }
    
    notifyListeners();
    _saveCart();
  }

  // Remove item from cart
  void removeItem(String id) {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
    _saveCart();
  }

  // Update item quantity
  void updateQuantity(String id, int quantity) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index >= 0) {
      if (quantity <= 0) {
        removeItem(id);
      } else {
        _items[index].quantity = quantity;
        notifyListeners();
        _saveCart();
      }
    }
  }

  // Increase item quantity
  void increaseQuantity(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index >= 0) {
      _items[index].quantity += 1;
      notifyListeners();
      _saveCart();
    }
  }

  // Decrease item quantity
  void decreaseQuantity(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity -= 1;
      } else {
        removeItem(id);
        return;
      }
      notifyListeners();
      _saveCart();
    }
  }

  // Clear entire cart
  void clearCart() {
    _items.clear();
    notifyListeners();
    _saveCart();
  }

  // Check if item exists in cart
  bool isInCart(String id) {
    return _items.any((item) => item.id == id);
  }

  // Get item quantity
  int getItemQuantity(String id) {
    final item = _items.firstWhere(
      (item) => item.id == id,
      orElse: () => CartItem(
        id: '',
        name: '',
        description: '',
        imageUrl: '',
        price: 0,
        quantity: 0,
      ),
    );
    return item.quantity;
  }
}