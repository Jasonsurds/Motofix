import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/vendor_orders_provider.dart';
import '../../widgets/shared/notification_badge.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<VendorOrdersProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E5BFF),
        elevation: 0,
        title: const Text(
          'My Orders',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        actions: [
          const NotificationBadge(),
        ],
      ),
      body: StreamBuilder<List<VendorOrder>>(
        stream: orderProvider.getOrdersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final allOrders = snapshot.data ?? [];

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPageHeader(),
                allOrders.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(child: Text('You have no orders yet.')),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: allOrders.length,
                        itemBuilder: (context, index) {
                          final order = allOrders[index];
                          return _buildOrderCard(context, order);
                        },
                      ),
                const SizedBox(height: 100), // Space for bottom nav
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPageHeader() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'My Orders',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1D2D),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Track your parts delivery',
            style: TextStyle(
              fontSize: 14,
              color: const Color(0xFF2E5BFF).withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, VendorOrder order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8EFFF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.id,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF1A1D2D),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${order.date} ${order.time}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.blueGrey,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  _buildPaymentBadge(order.paymentMethod),
                  const SizedBox(width: 8),
                  _buildStatusBadge(order.status),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE8EFFF),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...order.items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          const Icon(Icons.circle, size: 6, color: Color(0xFF2E5BFF)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item,
                              style: const TextStyle(fontSize: 13, color: Color(0xFF1A1D2D)),
                            ),
                          ),
                        ],
                      ),
                    )),
                const Divider(height: 24, color: Colors.white24),
                _buildSummaryRow('Total Items', '${order.itemsCount} parts'),
                const SizedBox(height: 8),
                _buildSummaryRow('Total Amount', '₱${order.totalAmount.toInt()}'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(_getStatusIcon(order.status), size: 18, color: const Color(0xFF2E5BFF)),
                  const SizedBox(width: 8),
                  Text(
                    _getStatusText(order.status),
                    style: const TextStyle(
                      color: Color(0xFF2E5BFF),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              if (order.status == VendorOrderStatus.delivered)
                ElevatedButton(
                  onPressed: () {
                    Provider.of<VendorOrdersProvider>(context, listen: false).updateOrderStatus(order.id, VendorOrderStatus.completed);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order Confirmed Received!')));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    minimumSize: const Size(0, 36),
                  ),
                  child: const Text('Order Received', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                )
              else
                TextButton(
                  onPressed: () => _showOrderDetailsBottomSheet(context, order),
                  child: const Text(
                    'View Details',
                    style: TextStyle(
                      color: Color(0xFF2E5BFF),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.blueGrey, fontSize: 14),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF2E5BFF),
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  IconData _getStatusIcon(VendorOrderStatus status) {
    switch (status) {
      case VendorOrderStatus.pending: return Icons.access_time;
      case VendorOrderStatus.processing: return Icons.settings;
      case VendorOrderStatus.ready: return Icons.inventory_2_outlined;
      case VendorOrderStatus.delivering: return Icons.motorcycle;
      case VendorOrderStatus.delivered: return Icons.how_to_reg_outlined;
      case VendorOrderStatus.completed: return Icons.check_circle_outline;
      case VendorOrderStatus.cancelled: return Icons.cancel_outlined;
    }
  }

  String _getStatusText(VendorOrderStatus status) {
    return status.toString().split('.').last.toUpperCase();
  }

  Widget _buildPaymentBadge(String method) {
    Color color;
    switch (method) {
      case 'GCash': color = Colors.blue; break;
      case 'PayPal': color = Colors.indigo; break;
      default: color = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        method,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStatusBadge(VendorOrderStatus status) {
    Color bgColor;
    Color textColor;
    String label;

    switch (status) {
      case VendorOrderStatus.pending:
        bgColor = const Color(0xFFFFF3E0);
        textColor = Colors.orange;
        label = 'Pending';
        break;
      case VendorOrderStatus.processing:
        bgColor = const Color(0xFFE8EFFF);
        textColor = const Color(0xFF2E5BFF);
        label = 'Processing';
        break;
      case VendorOrderStatus.ready:
        bgColor = const Color(0xFFF3E5F5);
        textColor = Colors.purple;
        label = 'Ready';
        break;
      case VendorOrderStatus.delivering:
        bgColor = const Color(0xFFE3F2FD);
        textColor = Colors.blue;
        label = 'Delivering';
        break;
      case VendorOrderStatus.delivered:
        bgColor = const Color(0xFFE8F5E9);
        textColor = Colors.green;
        label = 'Delivered';
        break;
      case VendorOrderStatus.completed:
        bgColor = const Color(0xFFE8F5E9);
        textColor = Colors.green;
        label = 'Completed';
        break;
      case VendorOrderStatus.cancelled:
        bgColor = const Color(0xFFFFEBEE);
        textColor = Colors.red;
        label = 'Cancelled';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showOrderDetailsBottomSheet(BuildContext context, VendorOrder order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Order Details',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1D2D),
              ),
            ),
            const SizedBox(height: 20),
            _buildDetailRow('Order ID', order.id),
            _buildDetailRow('Date', '${order.date} ${order.time}'),
            _buildDetailRow('Payment Method', order.paymentMethod),
            _buildDetailRow('Status', _getStatusText(order.status)),
            if (order.riderName != null) _buildDetailRow('Rider', order.riderName!),
            const SizedBox(height: 16),
            const Text(
              'Items',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF1A1D2D),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE8EFFF)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: order.items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, size: 16, color: Color(0xFF2E5BFF)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item,
                          style: const TextStyle(fontSize: 14, color: Color(0xFF1A1D2D)),
                        ),
                      ),
                    ],
                  ),
                )).toList(),
              ),
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Amount',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey,
                  ),
                ),
                Text(
                  '₱${order.totalAmount.toInt()}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E5BFF),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            if (order.status == VendorOrderStatus.delivered)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Provider.of<VendorOrdersProvider>(context, listen: false).updateOrderStatus(order.id, VendorOrderStatus.completed);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order Confirmed Received!')));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Text('Order Received', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            if (order.status == VendorOrderStatus.delivered) const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: order.status == VendorOrderStatus.delivered ? const Color(0xFFE8EFFF) : const Color(0xFF2E5BFF),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text('Close', style: TextStyle(color: order.status == VendorOrderStatus.delivered ? const Color(0xFF2E5BFF) : Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(color: Colors.blueGrey, fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(0xFF1A1D2D),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
