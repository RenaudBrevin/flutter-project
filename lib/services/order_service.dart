import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/order.dart';
import '../models/cart_item.dart';

class OrderService {
  static const String _ordersKey = 'user_orders';
  

  Future<List<Order>> getOrders({String? userId}) async {
    final prefs = await SharedPreferences.getInstance();
    final ordersJson = prefs.getString(_ordersKey);
    
    if (ordersJson == null) return [];
    
    final List<dynamic> ordersList = json.decode(ordersJson);
    final orders = ordersList.map((order) => Order.fromJson(order)).toList();
    

    if (userId != null) {
      return orders.where((order) => order.userId == userId).toList();
    }
    
    return orders;
  }
  

  Future<void> _saveOrders(List<Order> orders) async {
    final prefs = await SharedPreferences.getInstance();
    final ordersJson = json.encode(orders.map((order) => order.toJson()).toList());
    await prefs.setString(_ordersKey, ordersJson);
  }
  

  Future<Order> createOrder({
    required List<CartItem> items,
    required double totalAmount,
    String? userId,
  }) async {
    final orders = await getOrders();
    
    final newOrder = Order(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      items: items,
      totalAmount: totalAmount,
      createdAt: DateTime.now(),
      status: OrderStatus.pending,
      userId: userId,
    );
    
    orders.add(newOrder);
    await _saveOrders(orders);
    
    return newOrder;
  }
  

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    final orders = await getOrders();
    final orderIndex = orders.indexWhere((order) => order.id == orderId);
    
    if (orderIndex >= 0) {
      final updatedOrder = Order(
        id: orders[orderIndex].id,
        items: orders[orderIndex].items,
        totalAmount: orders[orderIndex].totalAmount,
        createdAt: orders[orderIndex].createdAt,
        status: status,
        userId: orders[orderIndex].userId,
      );
      
      orders[orderIndex] = updatedOrder;
      await _saveOrders(orders);
    }
  }
  

  Future<Order?> getOrderById(String orderId) async {
    final orders = await getOrders();
    try {
      return orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }
}