import 'package:flutter/foundation.dart';
import '../core/services/order_service.dart';
import '../core/services/notification_service.dart';
import '../models/order_model.dart';

class OrderProvider with ChangeNotifier {
  final OrderService _orderService = OrderService();

  bool _isLoading = false;
  String? _error;
  List<OrderModel> _orders = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<OrderModel> get orders => _orders;

  Future<void> fetchBuyerOrders() async {
    await fetchOrders(role: 'buyer');
  }

  Future<void> fetchSellerOrders() async {
    await fetchOrders(role: 'seller');
  }

  Future<void> fetchOrders({String role = 'buyer'}) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _orders = await _orderService.getOrders(role: role);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> createOrder({
    required String timberId,
    required int quantity,
    required String deliveryAddress,
    String? deliveryCounty,
    String? deliveryPhone,
    String? deliveryNotes,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _orderService.createOrder(
        timberId: timberId,
        quantity: quantity,
        deliveryAddress: deliveryAddress,
        deliveryCounty: deliveryCounty,
        deliveryPhone: deliveryPhone,
        deliveryNotes: deliveryNotes,
      );

      if (response.success && response.data != null) {
        // Extract order ID from wrapped success response
        final orderId = response.data['data']['id']?.toString();
        
        if (orderId != null) {
          // Success notification
          await NotificationService().showNotification(
            title: 'Order Placed!',
            body: 'Your order has been successfully created. Go to profile to see status.',
          );
          
          await fetchOrders();
          _isLoading = false;
          notifyListeners();
          return orderId;
        }
        _isLoading = false;
        notifyListeners();
        return orderId;
      } else {
        _error = response.error ?? 'Failed to place order';
        _isLoading = false;
        notifyListeners();
        return null;
      }
    } catch (e) {
      _error = 'An unexpected error occurred: $e';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateOrderStatus(String orderId, String status, {String? note}) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _orderService.updateOrderStatus(
        orderId: orderId,
        status: status,
        note: note,
      );

      if (response.success) {
        // Optimistically update the list if possible or just fetch again
        await fetchOrders();
        return true;
      } else {
        _error = response.error ?? 'Failed to update order status';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'An unexpected error occurred: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
