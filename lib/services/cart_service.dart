import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartService {
  static const String _cartKey = 'shopping_cart';
  

  Future<List<CartItem>> getCartItems() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = prefs.getString(_cartKey);
    
    if (cartJson == null) return [];
    
    final List<dynamic> cartList = json.decode(cartJson);
    return cartList.map((item) => CartItem.fromJson(item)).toList();
  }
  

  Future<void> _saveCart(List<CartItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = json.encode(items.map((item) => item.toJson()).toList());
    await prefs.setString(_cartKey, cartJson);
  }
  

  Future<void> addToCart(Product product, {int quantity = 1}) async {
    final cartItems = await getCartItems();
    

    final existingItemIndex = cartItems.indexWhere(
      (item) => item.product.id == product.id,
    );
    
    if (existingItemIndex >= 0) {

      cartItems[existingItemIndex].quantity += quantity;
    } else {

      cartItems.add(CartItem(product: product, quantity: quantity));
    }
    
    await _saveCart(cartItems);
  }
  

  Future<void> updateQuantity(int productId, int quantity) async {
    final cartItems = await getCartItems();
    
    if (quantity <= 0) {

      cartItems.removeWhere((item) => item.product.id == productId);
    } else {

      final itemIndex = cartItems.indexWhere(
        (item) => item.product.id == productId,
      );
      if (itemIndex >= 0) {
        cartItems[itemIndex].quantity = quantity;
      }
    }
    
    await _saveCart(cartItems);
  }
  

  Future<void> removeFromCart(int productId) async {
    final cartItems = await getCartItems();
    cartItems.removeWhere((item) => item.product.id == productId);
    await _saveCart(cartItems);
  }
  

  Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
  }
  

  Future<double> getCartTotal() async {
    final cartItems = await getCartItems();
    return cartItems.fold<double>(0.0, (total, item) => total + item.totalPrice);
  }
  

  Future<int> getCartItemsCount() async {
    final cartItems = await getCartItems();
    return cartItems.fold<int>(0, (total, item) => total + item.quantity);
  }
}