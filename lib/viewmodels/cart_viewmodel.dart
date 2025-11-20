import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/cart_service.dart';

class CartViewModel extends ChangeNotifier {
  final CartService _cartService = CartService();
  
  List<CartItem> _items = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<CartItem> get items => _items;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get hasError => _errorMessage.isNotEmpty;
  bool get isEmpty => _items.isEmpty;
  int get itemsCount => _items.fold(0, (total, item) => total + item.quantity);
  double get totalAmount => _items.fold(0.0, (total, item) => total + item.totalPrice);
    String get formattedTotal {
    return '${totalAmount.toStringAsFixed(2).replaceAll('.', ',')} €';
  }

  int get totalItems {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  CartViewModel() {
    loadCart();
  }

  Future<void> loadCart() async {
    _setLoading(true);
    _clearError();

    try {
      _items = await _cartService.getCartItems();
    } catch (error) {
      _setError('Impossible de charger le panier');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addToCart(Product product, {int quantity = 1}) async {
    try {
      await _cartService.addToCart(product, quantity: quantity);
      await loadCart();
    } catch (error) {
      _setError('Impossible d\'ajouter au panier');
    }
  }

  Future<void> updateQuantity(int productId, int quantity) async {
    try {
      await _cartService.updateQuantity(productId, quantity);
      await loadCart();
    } catch (error) {
      _setError('Impossible de mettre à jour la quantité');
    }
  }

  Future<void> removeFromCart(int productId) async {
    try {
      await _cartService.removeFromCart(productId);
      await loadCart();
    } catch (error) {
      _setError('Impossible de supprimer l\'article');
    }
  }

  Future<void> clearCart() async {
    try {
      await _cartService.clearCart();
      _items.clear();
      notifyListeners();
    } catch (error) {
      _setError('Impossible de vider le panier');
    }
  }

  bool isInCart(int productId) {
    return _items.any((item) => item.product.id == productId);
  }

  int getQuantityInCart(int productId) {
    final item = _items.where((item) => item.product.id == productId);
    return item.isNotEmpty ? item.first.quantity : 0;
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = '';
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }
}