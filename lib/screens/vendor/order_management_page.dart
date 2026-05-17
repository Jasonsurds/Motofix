import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/vendor_orders_provider.dart';

class OrderManagementPage extends StatefulWidget {
  const OrderManagementPage({super.key});

  @override
  State<OrderManagementPage> createState() => _OrderManagementPageState();
}

class _OrderManagementPageState extends State<OrderManagementPage> {
  String _activeTab = 'All';

  @override
  Widget build(BuildContext context) {
    final vendorProvider = Provider.of<VendorOrdersProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E5BFF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'MotoFix',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded, color: Colors.white),
          ),
        ],
      ),
      body: StreamBuilder<List<VendorOrder>>(
        stream: vendorProvider.getOrdersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final allOrders = snapshot.data ?? [];
          final filteredOrders = _getFilteredOrders(allOrders);

          return Column(
            children: [
              _buildSubHeader(),
              _buildFilterTabs(),
              Expanded(
                child: filteredOrders.isEmpty
                    ? const Center(child: Text('No orders found'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        itemCount: filteredOrders.length,
                        itemBuilder: (context, index) {
                          return _buildOrderCard(context, filteredOrders[index], vendorProvider);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSubHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      color: Colors.white,
      child: Row(
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Orders Management',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A237E),
                ),
              ),
              Text(
                'Track and manage orders',
                style: TextStyle(color: Colors.blueGrey, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    final tabs = ['All', 'Pending', 'Ready', 'Done'];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: tabs.map((tab) {
            final isSelected = _activeTab == tab;
            return GestureDetector(
              onTap: () => setState(() => _activeTab = tab),
              child: Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF2E5BFF) : const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  tab,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.blueGrey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  List<VendorOrder> _getFilteredOrders(List<VendorOrder> allOrders) {
    if (_activeTab == 'All') return allOrders;
    if (_activeTab == 'Pending') return allOrders.where((o) => o.status == VendorOrderStatus.pending).toList();
    if (_activeTab == 'Ready') return allOrders.where((o) => o.status == VendorOrderStatus.ready || o.status == VendorOrderStatus.delivering).toList();
    if (_activeTab == 'Done') return allOrders.where((o) => o.status == VendorOrderStatus.completed || o.status == VendorOrderStatus.delivered).toList();
    return allOrders;
  }

  void _showRiderAssignmentDialog(BuildContext context, VendorOrder order, VendorOrdersProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Assign a Rider', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
            const SizedBox(height: 8),
            const Text('Select a registered rider to deliver this order.', style: TextStyle(color: Colors.blueGrey)),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'rider').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final riders = snapshot.data?.docs ?? [];

                  if (riders.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.motorcycle_outlined, size: 48, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('No riders registered yet.', style: TextStyle(color: Colors.blueGrey)),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: riders.length,
                    itemBuilder: (context, index) {
                      final riderData = riders[index].data() as Map<String, dynamic>;
                      final String riderName = riderData['fullName'] ?? 'Unknown Rider';
                      final String riderId = riders[index].id;

                      return ListTile(
                        leading: const CircleAvatar(backgroundColor: Color(0xFFE8EFFF), child: Icon(Icons.person, color: Color(0xFF2E5BFF))),
                        title: Text(riderName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: const Text('Available • Active Partner'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          provider.updateOrderStatus(order.id, VendorOrderStatus.ready, riderName: riderName, riderId: riderId);
                          
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Rider $riderName assigned!'), backgroundColor: Colors.green));
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, VendorOrder order, VendorOrdersProvider provider) {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                order.id,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Color(0xFF1A237E),
                ),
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
          const SizedBox(height: 8),
          Text(
            order.customerName,
            style: const TextStyle(color: Color(0xFF2E5BFF), fontWeight: FontWeight.w500),
          ),
          Text(
            '${order.date} ${order.time}',
            style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...order.items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline, size: 14, color: Color(0xFF2E5BFF)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item,
                              style: const TextStyle(fontSize: 13, color: Color(0xFF1A237E)),
                            ),
                          ),
                        ],
                      ),
                    )),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${order.itemsCount} items', style: const TextStyle(color: Colors.blueGrey)),
                    Text(
                      '₱${order.totalAmount.toInt()}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildActionButtons(order, provider),
        ],
      ),
    );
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
        label = 'pending';
        break;
      case VendorOrderStatus.processing:
        bgColor = const Color(0xFFE8EFFF);
        textColor = const Color(0xFF2E5BFF);
        label = 'processing';
        break;
      case VendorOrderStatus.ready:
        bgColor = const Color(0xFFF3E5F5);
        textColor = Colors.purple;
        label = 'ready';
        break;
      case VendorOrderStatus.delivering:
        bgColor = const Color(0xFFE3F2FD);
        textColor = Colors.blue;
        label = 'delivering';
        break;
      case VendorOrderStatus.delivered:
        bgColor = const Color(0xFFE8F5E9);
        textColor = Colors.green;
        label = 'delivered';
        break;
      case VendorOrderStatus.completed:
        bgColor = const Color(0xFFE8F5E9);
        textColor = Colors.green;
        label = 'completed';
        break;
      case VendorOrderStatus.cancelled:
        bgColor = const Color(0xFFFFEBEE);
        textColor = Colors.red;
        label = 'cancelled';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(color: textColor, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildActionButtons(VendorOrder order, VendorOrdersProvider provider) {
    if (order.status == VendorOrderStatus.pending) {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: () => provider.updateOrderStatus(order.id, VendorOrderStatus.processing),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E5BFF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Accept Order', style: TextStyle(color: Colors.white)),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: () => provider.updateOrderStatus(order.id, VendorOrderStatus.cancelled),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFEBEE),
              foregroundColor: Colors.red,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Reject'),
          ),
        ],
      );
    }

    if (order.status == VendorOrderStatus.processing) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () => provider.updateOrderStatus(order.id, VendorOrderStatus.ready),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2E5BFF),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Mark as Ready', style: TextStyle(color: Colors.white)),
        ),
      );
    }

    if (order.status == VendorOrderStatus.ready) {
      if (order.riderName != null) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3E0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.access_time, color: Colors.orange),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Waiting for ${order.riderName} to accept',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
                ),
              ),
            ],
          ),
        );
      }

      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => _showRiderAssignmentDialog(context, order, provider),
          icon: const Icon(Icons.motorcycle_outlined, color: Colors.white),
          label: const Text('Assign Rider', style: TextStyle(color: Colors.white)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2E5BFF),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      );
    }

    if (order.status == VendorOrderStatus.delivering) {
      return Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                const Icon(Icons.delivery_dining, color: Colors.blue),
                const SizedBox(width: 12),
                Expanded(child: Text('Assigned to: ${order.riderName}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue))),
              ],
            ),
          ),
        ],
      );
    }

    if ((order.status == VendorOrderStatus.completed || order.status == VendorOrderStatus.delivered) && order.riderName != null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Colors.green,
              child: Icon(Icons.person, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(order.riderName!, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const Text('ABC-1234', style: TextStyle(fontSize: 12, color: Colors.blueGrey)),
                ],
              ),
            ),
            Row(
              children: [
                const Icon(Icons.star, color: Colors.orange, size: 16),
                Text(' ${order.riderRating}', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(width: 8),
            const Icon(Icons.phone_outlined, color: Colors.green),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
