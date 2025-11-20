import 'package:flutter/foundation.dart';
import '../models/order.dart';
import '../models/cart_item.dart';
import '../services/order_service.dart';
import '../services/auth_service.dart';

class OrderViewModel extends ChangeNotifier {
  final OrderService _orderService = OrderService();
  final AuthService _authService = AuthService();
  
  List<Order> _orders = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get hasError => _errorMessage.isNotEmpty;

  OrderViewModel() {
    loadOrders();
  }

  Future<void> loadOrders() async {
    _setLoading(true);
    _clearError();

    try {
      final userId = _authService.currentUser?.uid;
      _orders = await _orderService.getOrders(userId: userId);
      _orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (error) {
      _setError('Impossible de charger les commandes');
    } finally {
      _setLoading(false);
    }
  }

  Future<Order?> createOrder({
    required List<CartItem> items,
    required double totalAmount,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final userId = _authService.currentUser?.uid;
      final order = await _orderService.createOrder(
        items: items,
        totalAmount: totalAmount,
        userId: userId,
      );
      
      await loadOrders();
      
      return order;
    } catch (error) {
      _setError('Impossible de créer la commande');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      await _orderService.updateOrderStatus(orderId, status);
      await loadOrders();
    } catch (error) {
      _setError('Impossible de mettre à jour la commande');
    }
  }

  Future<Order?> getOrderById(String orderId) async {
    try {
      return await _orderService.getOrderById(orderId);
    } catch (error) {
      _setError('Impossible de trouver la commande');
      return null;
    }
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

  String get totalSpent {
    if (orders.isEmpty) return '0,00 €';
    
    final total = orders
        .where((order) => order.status == OrderStatus.completed)
        .fold(0.0, (sum, order) => sum + order.totalAmount);
    
    return '${total.toStringAsFixed(2).replaceAll('.', ',')} €';
  }
}