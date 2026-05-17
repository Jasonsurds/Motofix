import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../providers/vendor_orders_provider.dart';

class DeliveryHistoryPage extends StatelessWidget {
  const DeliveryHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<VendorOrdersProvider>(context, listen: false);
    final user = FirebaseAuth.instance.currentUser;
    final String currentRiderId = user?.uid ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E5BFF),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const Text(
          'Delivery History',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<List<VendorOrder>>(
        stream: orderProvider.getOrdersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final allOrders = snapshot.data ?? [];
          // Filter for completed orders assigned to THIS rider
          final historyOrders = allOrders.where((order) => 
            order.riderId == currentRiderId && 
            (order.status == VendorOrderStatus.completed || order.status == VendorOrderStatus.delivered)
          ).toList();

          // Group by date
          final Map<String, List<VendorOrder>> groupedHistory = {};
          for (var order in historyOrders) {
            if (!groupedHistory.containsKey(order.date)) {
              groupedHistory[order.date] = [];
            }
            groupedHistory[order.date]!.add(order);
          }

          final totalEarnings = historyOrders.length * 50.0; // Mock 50 PHP per delivery

          return Column(
            children: [
              _buildSummaryCard(historyOrders.length, totalEarnings),
              Expanded(
                child: historyOrders.isEmpty
                    ? const Center(child: Text('No delivery history found.', style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: groupedHistory.keys.length,
                        itemBuilder: (context, index) {
                          final date = groupedHistory.keys.elementAt(index);
                          final items = groupedHistory[date]!;
                          final dailyEarnings = items.length * 50.0;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildDateHeader(date, dailyEarnings),
                              ...items.map((order) => _buildDeliveryCard(order)),
                              const SizedBox(height: 20),
                            ],
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(int count, double earnings) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00C853), Color(0xFF009624)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withAlpha(50),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildSummaryItem('Total Deliveries', '$count'),
          _buildSummaryItem('Total Earnings', '₱${earnings.toInt()}'),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildDateHeader(String date, double earnings) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Icon(Icons.calendar_today_outlined, size: 16, color: Colors.blue.shade300),
          const SizedBox(width: 8),
          Text(date, style: const TextStyle(color: Color(0xFF2E5BFF), fontWeight: FontWeight.bold, fontSize: 15)),
          const Expanded(child: Divider(indent: 12, endIndent: 12, color: Color(0xFFE8EFFF))),
          Text('₱${earnings.toInt()}', style: TextStyle(color: Colors.blue.shade300, fontSize: 13, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildDeliveryCard(VendorOrder order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8EFFF)),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(order.id, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A237E))),
              const Text('₱50', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF00C853))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(order.customerName, style: TextStyle(color: Colors.blue.shade700, fontSize: 14)),
              const Row(
                children: [
                  Icon(Icons.check_circle_outline, color: Colors.green, size: 14),
                  const SizedBox(width: 4),
                  Text('COMPLETED', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.payment, size: 16, color: Colors.blue.shade300),
              const SizedBox(width: 4),
              Text(order.paymentMethod, style: TextStyle(fontSize: 13, color: Colors.blue.shade300)),
              const Spacer(),
              Text('${order.itemsCount} items', style: TextStyle(color: Colors.blue.shade300, fontSize: 12)),
              const SizedBox(width: 12),
              Text(order.time, style: TextStyle(color: Colors.blue.shade300, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}
