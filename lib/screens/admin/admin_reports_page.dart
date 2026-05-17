import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminReportsPage extends StatelessWidget {
  const AdminReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E5BFF),
        elevation: 0,
        title: const Text('System Reports', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back, color: Colors.white)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('orders').snapshots(),
        builder: (context, ordersSnapshot) {
          if (!ordersSnapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, usersSnapshot) {
              if (!usersSnapshot.hasData) return const Center(child: CircularProgressIndicator());

              final orders = ordersSnapshot.data!.docs;
              final users = usersSnapshot.data!.docs;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Financial Overview'),
                    _buildFinancialSummary(orders),
                    const SizedBox(height: 32),
                    
                    _buildSectionTitle('Order Fulfillment'),
                    _buildOrderFulfillment(orders),
                    const SizedBox(height: 32),
                    
                    _buildSectionTitle('User Demographics'),
                    _buildUserGrowth(users),
                    const SizedBox(height: 32),
                    
                    _buildSectionTitle('Top Performing Vendors'),
                    _buildTopVendors(orders, users),
                    const SizedBox(height: 40),
                  ],
                ),
              );
            }
          );
        }
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
    );
  }

  Widget _buildFinancialSummary(List<QueryDocumentSnapshot> orders) {
    final completedOrders = orders.where((doc) => (doc.data() as Map)['status'] == 'completed').toList();
    
    double totalGmv = 0;
    for (var doc in completedOrders) {
      totalGmv += ((doc.data() as Map)['totalAmount'] ?? 0).toDouble();
    }
    
    final double commission = totalGmv * 0.10;
    final double vendorPayouts = totalGmv * 0.90;

    final formatCurrency = NumberFormat.currency(locale: 'en_PH', symbol: '₱');

    return Column(
      children: [
        _buildLargeCard(
          'Total Gross Sales (GMV)', 
          formatCurrency.format(totalGmv),
          Icons.monetization_on_outlined, 
          Colors.orange
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildSmallCard('Admin Commission (10%)', formatCurrency.format(commission), Icons.account_balance_wallet, Colors.green)),
            const SizedBox(width: 16),
            Expanded(child: _buildSmallCard('Vendor Payouts (90%)', formatCurrency.format(vendorPayouts), Icons.payments_outlined, Colors.purple)),
          ],
        ),
      ],
    );
  }

  Widget _buildOrderFulfillment(List<QueryDocumentSnapshot> orders) {
    final int totalOrders = orders.length;
    final int completed = orders.where((doc) => (doc.data() as Map)['status'] == 'completed').length;
    final int cancelled = orders.where((doc) => (doc.data() as Map)['status'] == 'cancelled').length;
    final int activePipeline = totalOrders - completed - cancelled;
    
    final double completionRate = totalOrders > 0 ? (completed / totalOrders) * 100 : 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.withAlpha(30)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildFulfillmentStat('Completed', '$completed', Colors.green),
              _buildFulfillmentStat('Pipeline', '$activePipeline', Colors.blue),
              _buildFulfillmentStat('Cancelled', '$cancelled', Colors.red),
            ],
          ),
          const SizedBox(height: 24),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('Completion Rate', style: TextStyle(fontSize: 12, color: Colors.blueGrey)),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: totalOrders > 0 ? (completed / totalOrders) : 0,
                    minHeight: 10,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text('${completionRate.toStringAsFixed(1)}%', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFulfillmentStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
      ],
    );
  }

  Widget _buildUserGrowth(List<QueryDocumentSnapshot> users) {
    final int customers = users.where((doc) => (doc.data() as Map)['role'] == 'customer').length;
    final int vendors = users.where((doc) => (doc.data() as Map)['role'] == 'vendor').length;
    final int riders = users.where((doc) => (doc.data() as Map)['role'] == 'rider').length;

    return Row(
      children: [
        Expanded(child: _buildUserStatCard('Customers', customers, Icons.person_outline, Colors.blue)),
        const SizedBox(width: 12),
        Expanded(child: _buildUserStatCard('Vendors', vendors, Icons.storefront, Colors.purple)),
        const SizedBox(width: 12),
        Expanded(child: _buildUserStatCard('Riders', riders, Icons.motorcycle, Colors.orange)),
      ],
    );
  }

  Widget _buildUserStatCard(String label, int count, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withAlpha(50))),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text('$count', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
        ],
      ),
    );
  }

  Widget _buildTopVendors(List<QueryDocumentSnapshot> orders, List<QueryDocumentSnapshot> users) {
    final completedOrders = orders.where((doc) => (doc.data() as Map)['status'] == 'completed').toList();
    
    // Calculate revenue per vendor
    final Map<String, double> vendorRevenue = {};
    for (var doc in completedOrders) {
      final data = doc.data() as Map;
      final String vendorId = data['vendorId'] ?? '';
      if (vendorId.isNotEmpty) {
        vendorRevenue[vendorId] = (vendorRevenue[vendorId] ?? 0) + ((data['totalAmount'] ?? 0).toDouble());
      }
    }

    if (vendorRevenue.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text('No vendor sales data yet.', style: TextStyle(color: Colors.grey)),
      );
    }

    // Sort vendors by revenue
    final sortedVendors = vendorRevenue.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    final top5 = sortedVendors.take(5).toList();
    final formatCurrency = NumberFormat.currency(locale: 'en_PH', symbol: '₱');

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: top5.length,
      itemBuilder: (context, index) {
        final vendorId = top5[index].key;
        final revenue = top5[index].value;
        
        // Find vendor name
        QueryDocumentSnapshot? vendorDoc;
        try {
          vendorDoc = users.firstWhere((doc) => doc.id == vendorId);
        } catch (_) {}
        
        final vendorName = vendorDoc != null ? (vendorDoc.data() as Map)['fullName'] ?? 'Unknown Vendor' : 'Unknown Vendor';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.blue.withAlpha(20))),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: index == 0 ? Colors.amber.withAlpha(50) : Colors.blue.withAlpha(20),
                child: Text('#${index + 1}', style: TextStyle(color: index == 0 ? Colors.amber.shade800 : Colors.blue, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(vendorName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1A237E))),
              ),
              Text(formatCurrency.format(revenue), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLargeCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: color.withAlpha(50), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
              Icon(icon, color: Colors.white, size: 24),
            ],
          ),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSmallCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withAlpha(20), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(value, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(color: Colors.blueGrey, fontSize: 11)),
        ],
      ),
    );
  }
}
