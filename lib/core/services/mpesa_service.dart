import '../constants/api_endpoints.dart';
import 'api_service.dart';

class MpesaService {
  final ApiService _apiService = ApiService();

  Future<ApiResponse> initiateStkPush({
    required String orderId,
    required String phoneNumber,
  }) async {
    final normalizedPhone = _normalizePhone(phoneNumber);
    
    return await _apiService.post(
      ApiEndpoints.paymentsInitiate,
      body: {
        'order_id': int.tryParse(orderId) ?? orderId,
        'phone_number': normalizedPhone,
      },
    );
  }

  Future<ApiResponse> getPaymentStatus(String orderId) async {
    final url = '${ApiEndpoints.paymentsStatus}$orderId/';
    return await _apiService.get(url);
  }

  String _normalizePhone(String phone) {
    // Remove any non-digits (spaces, +, -, etc)
    String cleaned = phone.replaceAll(RegExp(r'\D'), '');
    
    // If starts with 07... or 01... convert to 254...
    if (cleaned.startsWith('0')) {
      cleaned = '254${cleaned.substring(1)}';
    }
    
    // If it starts with 7... or 1... and has 9 digits, prefix with 254
    if (cleaned.length == 9 && (cleaned.startsWith('7') || cleaned.startsWith('1'))) {
      cleaned = '254$cleaned';
    }

    // Default return if no match, backend will handle validation
    return cleaned;
  }
}
