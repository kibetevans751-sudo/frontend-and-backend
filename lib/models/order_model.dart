import 'package:intl/intl.dart';

class OrderModel {
  final String id;
  final String orderNumber;
  final String timber;
  final String timberTitle;
  final String buyer;
  final String buyerName;
  final String seller;
  final String sellerName;
  final int quantity;
  final double pricePerUnit;
  final double totalAmount;
  final String status;
  final String paymentStatus;
  final String? paymentMethod;
  final String deliveryAddress;
  final String? deliveryNotes;
  final DateTime? estimatedDelivery;
  final double length;
  final double width;
  final double thickness;
  final DateTime createdAt;
  final DateTime updatedAt;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.timber,
    required this.timberTitle,
    required this.buyer,
    required this.buyerName,
    required this.seller,
    required this.sellerName,
    required this.quantity,
    required this.pricePerUnit,
    required this.totalAmount,
    required this.status,
    required this.paymentStatus,
    this.paymentMethod,
    required this.deliveryAddress,
    this.deliveryNotes,
    this.estimatedDelivery,
    required this.length,
    required this.width,
    required this.thickness,
    required this.createdAt,
    required this.updatedAt,
  });

  String get totalFormatted => 'KES ${totalAmount.toStringAsFixed(2)}';
  String get updatedAtFormatted => DateFormat('MMM d, yyyy HH:mm').format(updatedAt);
  String get dimensionsFormatted {
    if (length == 0 && width == 0 && thickness == 0) return '';
    return '${length}m x ${width}m x ${thickness}m';
  }
  bool get canCancel => status == 'pending' || status == 'processing';
  bool get isPaid => paymentStatus == 'completed';

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final timberData = json['timber'];
    return OrderModel(
      id: json['id']?.toString() ?? '',
      orderNumber: json['order_number'] ?? '',
      timber: _parseNestedId(timberData),
      timberTitle: _parseNestedValue(timberData, 'title'),
      buyer: _parseNestedId(json['buyer']),
      buyerName: _parseNestedValue(json['buyer'], 'username'),
      seller: _parseNestedId(json['seller']),
      sellerName: _parseNestedValue(json['seller'], 'username'),
      quantity: int.tryParse(json['quantity']?.toString() ?? '0') ?? 0,
      pricePerUnit: double.tryParse(json['unit_price']?.toString() ?? '0.0') ?? 0.0,
      totalAmount: double.tryParse(json['total_amount']?.toString() ?? '0.0') ?? 0.0,
      status: json['status'] ?? 'pending',
      paymentStatus: json['payment_status'] ?? 'pending',
      paymentMethod: json['payment_method'],
      deliveryAddress: json['delivery_address'] ?? '',
      deliveryNotes: json['delivery_notes'],
      estimatedDelivery: json['estimated_delivery'] != null
          ? DateTime.parse(json['estimated_delivery'])
          : null,
      length: double.tryParse(_parseNestedValue(timberData, 'length')) ?? 0.0,
      width: double.tryParse(_parseNestedValue(timberData, 'width')) ?? 0.0,
      thickness: double.tryParse(_parseNestedValue(timberData, 'thickness')) ?? 0.0,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'timber': timber,
      'quantity': quantity,
      'delivery_address': deliveryAddress,
      'delivery_notes': deliveryNotes,
    };
  }

  static String _parseNestedId(dynamic data) {
    if (data is Map) return data['id']?.toString() ?? '';
    return data?.toString() ?? '';
  }

  static String _parseNestedValue(dynamic data, String key) {
    if (data is Map) return data[key] ?? '';
    return '';
  }
}
