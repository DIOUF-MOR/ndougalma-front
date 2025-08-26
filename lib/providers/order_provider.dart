import 'package:flutter/foundation.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class OrderProvider with ChangeNotifier {
  List<Order> _orders = [];
  List<OrderItem> _cart = [];
  Order? _currentOrder;
  bool _isLoading = false;

  List<Order> get orders => _orders;
  List<OrderItem> get cart => _cart;
  Order? get currentOrder => _currentOrder;
  bool get isLoading => _isLoading;

  double get cartTotal => _cart.fold(0, (sum, item) => sum + item.totalPrice);
  int get cartItemsCount => _cart.length;

  void addToCart(Product product, double quantity) {
    final existingIndex = _cart.indexWhere(
          (item) => item.productId == product.id,
    );

    if (existingIndex >= 0) {
      _cart[existingIndex] = OrderItem(
        productId: product.id,
        productName: product.name,
        quantity: _cart[existingIndex].quantity + quantity,
        unit: product.unit,
        unitPrice: product.price,
        totalPrice: (_cart[existingIndex].quantity + quantity) * product.price,
      );
    } else {
      _cart.add(OrderItem(
        productId: product.id,
        productName: product.name,
        quantity: quantity,
        unit: product.unit,
        unitPrice: product.price,
        totalPrice: quantity * product.price,
      ));
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    _cart.removeWhere((item) => item.productId == productId);
    notifyListeners();
  }

  void updateCartItemQuantity(String productId, double quantity) {
    final index = _cart.indexWhere((item) => item.productId == productId);
    if (index >= 0) {
      if (quantity <= 0) {
        _cart.removeAt(index);
      } else {
        _cart[index] = OrderItem(
          productId: _cart[index].productId,
          productName: _cart[index].productName,
          quantity: quantity,
          unit: _cart[index].unit,
          unitPrice: _cart[index].unitPrice,
          totalPrice: quantity * _cart[index].unitPrice,
        );
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  Future<void> createOrder(Location deliveryLocation, {String? notes}) async {
    if (_cart.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      final orderData = {
        'items': _cart.map((item) => item.toJson()).toList(),
        'deliveryLocation': deliveryLocation.toJson(),
        'notes': notes,
      };

      final response = await ApiService.createOrder(orderData);
      final order = Order.fromJson(response);

      _orders.insert(0, order);
      _currentOrder = order;
      clearCart();

      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadOrders() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.getOrders();
      _orders = response.map<Order>((json) => Order.fromJson(json)).toList();
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> cancelOrder(String orderId) async {
    try {
      await ApiService.cancelOrder(orderId);
      final index = _orders.indexWhere((order) => order.id == orderId);
      if (index >= 0) {
        _orders[index] = Order.fromJson({
          ..._orders[index].toJson(),
          'status': 'cancelled',
          'updatedAt': DateTime.now().toIso8601String(),
        });
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  void updateOrderStatus(String orderId, OrderStatus status) {
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index >= 0) {
      final orderJson = _orders[index].toJson();
      orderJson['status'] = status.toString().split('.').last;
      orderJson['updatedAt'] = DateTime.now().toIso8601String();
      _orders[index] = Order.fromJson(orderJson);
      notifyListeners();
    }
  }
}
