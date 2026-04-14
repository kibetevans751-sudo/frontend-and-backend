import '../constants/api_endpoints.dart';
import 'api_service.dart';
import '../../models/order_model.dart';

class OrderService {
  final ApiService _apiService = ApiService();

  Future<List<OrderModel>> getOrders({String role = 'buyer'}) async {
    final response = await _apiService.get(
      ApiEndpoints.orderList,
      queryParams: {'role': role},
    );
    
    if (response.success && response.data != null) {
      final data = response.data;
      List<dynamic> ordersData = [];
      
      if (data is Map) {
        if (data.containsKey('results') && data['results'] != null) {
          ordersData = data['results'] as List;
        } else if (data.containsKey('data') && data['data'] != null) {
          // Some custom wrappers might use 'data'
          final dynamic innerData = data['data'];
          if (innerData is List) {
            ordersData = innerData;
          } else if (innerData is Map && innerData.containsKey('results')) {
            ordersData = innerData['results'] as List;
          }
        }
      } else if (data is List) {
        ordersData = data;
      }
      
      return ordersData.map((json) => OrderModel.fromJson(json as Map<String, dynamic>)).toList();
    }
    
    throw Exception(response.error ?? 'Failed to load orders');
  }

  Future<ApiResponse> createOrder({
    required String timberId,
    required int quantity,
    required String deliveryAddress,
    String? deliveryCounty,
    String? deliveryPhone,
    String? deliveryNotes,
  }) async {
    final body = {
      'timber': int.tryParse(timberId) ?? timberId,
      'quantity': quantity,
      'delivery_address': deliveryAddress,
    };

    if (deliveryCounty != null && deliveryCounty.isNotEmpty) {
      body['delivery_county'] = deliveryCounty;
    }
    if (deliveryPhone != null && deliveryPhone.isNotEmpty) {
      body['delivery_phone'] = deliveryPhone;
    }
    if (deliveryNotes != null && deliveryNotes.isNotEmpty) {
      body['delivery_notes'] = deliveryNotes;
    }

    return await _apiService.post(ApiEndpoints.orderCreate, body: body);
  }

  Future<ApiResponse> updateOrderStatus({
    required String orderId,
    required String status,
    String? note,
  }) async {
    final body = {
      'status': status,
    };
    if (note != null && note.isNotEmpty) {
      body['note'] = note;
    }

    // Backend: path('<int:pk>/status/', OrderStatusUpdateView.as_view(), ...)
    final url = '${ApiEndpoints.orderList}$orderId/status/';
    return await _apiService.patch(url, body: body);
  }
}
