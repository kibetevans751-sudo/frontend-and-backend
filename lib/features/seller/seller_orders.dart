import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../providers/order_provider.dart';
import '../../models/order_model.dart';

class SellerOrdersScreen extends StatefulWidget {
  const SellerOrdersScreen({super.key});

  @override
  State<SellerOrdersScreen> createState() => _SellerOrdersScreenState();
}

class _SellerOrdersScreenState extends State<SellerOrdersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrderProvider>(context, listen: false).fetchSellerOrders();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<OrderModel> _filterOrders(List<OrderModel> orders) {
    if (_searchQuery.isEmpty) return orders;
    return orders.where((order) {
      final query = _searchQuery.toLowerCase();
      return order.orderNumber.toLowerCase().contains(query) ||
             order.timberTitle.toLowerCase().contains(query) ||
             order.buyerName.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _updateStatus(String orderId, String currentStatus) async {
    final nextStatus = await showDialog<String>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Update Status'),
          children: ['pending', 'processing', 'shipped', 'delivered', 'cancelled']
              .map((status) => SimpleDialogOption(
                    onPressed: () => Navigator.pop(context, status),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(status.toUpperCase(), 
                          style: TextStyle(fontWeight: currentStatus == status ? FontWeight.bold : FontWeight.normal)),
                    ),
                  ))
              .toList(),
        );
      },
    );

    if (nextStatus != null && nextStatus != currentStatus && mounted) {
      await Provider.of<OrderProvider>(context, listen: false).updateOrderStatus(orderId, nextStatus);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search by Order #, Timber or Buyer...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty 
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Expanded(
            child: Consumer<OrderProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && provider.orders.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.error != null && provider.orders.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, size: 48, color: Colors.red),
                          const SizedBox(height: 16),
                          Text(
                            'Failed to load orders: ${provider.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => provider.fetchSellerOrders(),
                            child: const Text('Try Again'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final filteredOrders = _filterOrders(provider.orders);

                if (filteredOrders.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_bag_outlined, size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isEmpty ? 'No customer orders received yet.' : 'No matching orders found.',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                        if (_searchQuery.isEmpty) ...[
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: () => provider.fetchSellerOrders(),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Refresh Orders'),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => provider.fetchSellerOrders(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: filteredOrders.length,
                    itemBuilder: (context, index) {
                      final order = filteredOrders[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Order #${order.orderNumber}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(order.status.toUpperCase(), style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(order.timberTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              if (order.dimensionsFormatted.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'Dimensions: ${order.dimensionsFormatted}',
                                  style: const TextStyle(fontSize: 14, color: AppColors.primary, fontWeight: FontWeight.w500),
                                ),
                              ],
                              const SizedBox(height: 4),
                              Text('Buyer: ${order.buyerName}\nQty: ${order.quantity} | Total: ${order.totalFormatted}'),
                               const SizedBox(height: 12),
                               const Divider(),
                               _buildActionButtons(order),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(OrderModel order) {
    String? nextLabel;
    String? nextStatus;
    Color color = AppColors.primary;

    switch (order.status.toLowerCase()) {
      case 'pending':
        nextLabel = 'Accept Order';
        nextStatus = 'processing';
        color = Colors.blue;
        break;
      case 'processing':
        nextLabel = 'Ship Timber';
        nextStatus = 'shipped';
        color = Colors.orange;
        break;
      case 'shipped':
        nextLabel = 'Mark Delivered';
        nextStatus = 'delivered';
        color = Colors.green;
        break;
      default:
        return const SizedBox.shrink();
    }

    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _updateStatus(order.id, nextStatus!),
            icon: const Icon(Icons.check, size: 18),
            label: Text(nextLabel),
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: () => _showManualStatusUpdate(order.id, order.status),
          child: const Text('Other'),
        ),
      ],
    );
  }

  Future<void> _showManualStatusUpdate(String orderId, String currentStatus) async {
    final nextStatus = await showDialog<String>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Update Status'),
          children: ['pending', 'processing', 'shipped', 'delivered', 'cancelled']
              .map((status) => SimpleDialogOption(
                    onPressed: () => Navigator.pop(context, status),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(status.toUpperCase(), 
                          style: TextStyle(fontWeight: currentStatus == status ? FontWeight.bold : FontWeight.normal)),
                    ),
                  ))
              .toList(),
        );
      },
    );

    if (nextStatus != null && nextStatus != currentStatus && mounted) {
      await Provider.of<OrderProvider>(context, listen: false).updateOrderStatus(orderId, nextStatus);
    }
  }
}
