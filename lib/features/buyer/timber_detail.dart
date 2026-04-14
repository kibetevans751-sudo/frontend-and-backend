import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/timber_model.dart';
import '../../core/constants/colors.dart';
import '../../providers/order_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/mpesa_provider.dart';
import '../chat/chat_detail.dart';

class TimberDetailScreen extends StatelessWidget {
  final TimberModel timber;

  const TimberDetailScreen({super.key, required this.timber});

  void _showCheckoutSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return _CheckoutSheet(timber: timber);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Listing Details'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Timber Image Header
            Container(
              height: 250,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                image: timber.mainImage.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(timber.mainImage),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: timber.mainImage.isEmpty
                  ? const Icon(Icons.forest, size: 80, color: AppColors.textSecondary)
                  : null,
            ),
            
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          timber.title,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                        ),
                      ),
                      Text(
                        timber.priceFormatted,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${timber.timberType} • ${timber.location}',
                    style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  
                  // Description
                  const Text(
                    'Description',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    timber.description,
                    style: TextStyle(fontSize: 16, color: AppColors.textPrimary, height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  
                  // Specification Table
                  const Text(
                    'Specifications',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Table(
                    border: TableBorder.all(color: Colors.grey[300]!),
                    children: [
                      _buildTableRow('Available', '${timber.quantityAvailable} ${timber.unit}'),
                      _buildTableRow('Dimensions', '${timber.length ?? "-"}x${timber.width ?? "-"}x${timber.thickness ?? "-"} m'),
                      _buildTableRow('Seller', timber.sellerName),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                flex: 1,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final provider = Provider.of<ChatProvider>(context, listen: false);
                    final conv = await provider.startConversation(
                      timber.seller,
                      timberId: timber.id,
                    );
                    if (conv != null && context.mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatDetailScreen(
                            conversationId: conv.id,
                            title: timber.title,
                          ),
                        ),
                      );
                    } else if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(provider.error ?? 'Could not start chat'), backgroundColor: AppColors.error),
                      );
                    }
                  },
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('Chat'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () => _showCheckoutSheet(context),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppColors.primary,
                  ),
                  child: const Text('Purchase Now', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  TableRow _buildTableRow(String key, String value) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(key, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(value),
        ),
      ],
    );
  }
}

class _CheckoutSheet extends StatefulWidget {
  final TimberModel timber;
  
  const _CheckoutSheet({required this.timber});

  @override
  State<_CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<_CheckoutSheet> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController(text: '1');
  final _addressController = TextEditingController();
  final _countyController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();
  double _currentTotalSize = 0;

  @override
  void initState() {
    super.initState();
    _currentTotalSize = widget.timber.price;
    _quantityController.addListener(_updateTotal);
  }

  @override
  void dispose() {
    _quantityController.removeListener(_updateTotal);
    _quantityController.dispose();
    _addressController.dispose();
    _countyController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _updateTotal() {
    final qty = int.tryParse(_quantityController.text) ?? 0;
    setState(() {
      _currentTotalSize = widget.timber.price * qty;
    });
  }

  Future<void> _submitOrder() async {
    if (!_formKey.currentState!.validate()) return;
    
    final provider = Provider.of<OrderProvider>(context, listen: false);
    int qty = int.parse(_quantityController.text);
    double total = widget.timber.price * qty;
    final phone = _phoneController.text.trim();

    final orderId = await provider.createOrder(
      timberId: widget.timber.id,
      quantity: qty,
      deliveryAddress: _addressController.text.trim(),
      deliveryCounty: _countyController.text.trim(),
      deliveryPhone: phone,
      deliveryNotes: _notesController.text.trim(),
    );

    if (orderId != null) {
      Navigator.of(context).pop(); // close sheet
      _showSuccessDialog(context, orderId, phone, total);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Error placing order'), backgroundColor: AppColors.error),
      );
    }
  }

  void _showSuccessDialog(BuildContext context, String orderId, String phoneNumber, double amount) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Consumer<MpesaProvider>(
          builder: (context, mpesaProvider, _) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        color: AppColors.success,
                        size: 60,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Order Placed!',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'To confirm your order immediately, pay via M-PESA below. You will receive a PIN prompt on your phone.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Column(
                        children: [
                          const Text('AMOUNT TO PAY', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, letterSpacing: 1.2)),
                          const SizedBox(height: 4),
                          Text(
                            'KES ${amount.toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (mpesaProvider.error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          mpesaProvider.error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.error, fontSize: 12),
                        ),
                      ),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: mpesaProvider.isLoading 
                          ? null 
                          : () async {
                              final success = await mpesaProvider.initiatePayment(
                                orderId: orderId, 
                                phoneNumber: phoneNumber
                              );
                              if (success && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('STK Push sent! Enter your PIN on your phone.')),
                                );
                              }
                            },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[700],
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: mpesaProvider.isLoading
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Pay with M-PESA', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Pay Later / Close', style: TextStyle(color: AppColors.textSecondary)),
                    ),
                  ],
                ),
              ),
            );
          }
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Determine max quantity logic if applicable
    int maxQuantity = widget.timber.quantityAvailable;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16, right: 16, top: 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Checkout',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _quantityController,
                decoration: InputDecoration(labelText: 'Quantity (Max: $maxQuantity)'),
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Required';
                  final num = int.tryParse(val);
                  if (num == null || num < 1) return 'Invalid quantity';
                  if (num > maxQuantity) return 'Exceeds available stock';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Delivery Address'),
                validator: (val) => val!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              
              TextFormField(
                controller: _countyController,
                decoration: const InputDecoration(labelText: 'Delivery County (e.g. Nairobi)'),
                validator: (val) => val!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Phone Number'),
                keyboardType: TextInputType.phone,
                validator: (val) => val!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'Delivery Notes (Optional)'),
                maxLines: 2,
              ),
              const SizedBox(height: 24),
              
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Amount:', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      'KES ${_currentTotalSize.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 18),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Consumer<OrderProvider>(
                builder: (context, provider, _) {
                  return ElevatedButton(
                    onPressed: provider.isLoading ? null : _submitOrder,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: provider.isLoading 
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Confirm Order', style: TextStyle(fontSize: 16)),
                  );
                }
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
