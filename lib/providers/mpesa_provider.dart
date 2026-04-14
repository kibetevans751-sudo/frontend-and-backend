import 'package:flutter/foundation.dart';
import '../core/services/mpesa_service.dart';
import '../core/services/notification_service.dart';

class MpesaProvider with ChangeNotifier {
  final MpesaService _mpesaService = MpesaService();

  bool _isLoading = false;
  String? _error;
  String? _checkoutRequestId;

  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get checkoutRequestId => _checkoutRequestId;

  Future<bool> initiatePayment({
    required String orderId,
    required String phoneNumber,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _mpesaService.initiateStkPush(
        orderId: orderId,
        phoneNumber: phoneNumber,
      );

      if (response.success && response.data != null) {
        // Backend returns: { "success": true, "data": { "checkout_request_id": "...", "order_number": "..." } }
        final data = response.data['data'];
        _checkoutRequestId = data['checkout_request_id'];
        
        // Success notification
        await NotificationService().showNotification(
          title: 'Payment Prompt Sent',
          body: 'Check your phone to enter your M-PESA PIN.',
        );
        
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response.error ?? 'Failed to initiate M-Pesa payment';
        _isLoading = false;
        
        // Error notification
        await NotificationService().showNotification(
          title: 'Payment Error',
          body: _error!,
        );
        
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
