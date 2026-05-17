import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    final String currentVendorId = authService.currentUser?.uid ?? 'temp_vendor_id';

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
          'Sales & Reports',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded, color: Colors.white),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('vendorId', isEqualTo: currentVendorId)
            .where('status', isEqualTo: 'completed')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snapshot.data?.docs ?? [];
          
          // Calculate Stats
          double totalRevenue = 0;
          int totalOrders = orders.length;
          int totalProductsSold = 0;
          Map<String, Map<String, dynamic>> productStats = {};

          for (var doc in orders) {
            final data = doc.data() as Map<String, dynamic>;
            final double amount = (data['totalAmount'] ?? 0).toDouble();
            totalRevenue += amount;

            final List items = data['items'] ?? [];
            for (var item in items) {
              final String name = item['name'] ?? 'Unknown Product';
              final int qty = (item['quantity'] ?? 0).toInt();
              totalProductsSold += qty;

              if (productStats.containsKey(name)) {
                productStats[name]!['sold'] += qty;
                productStats[name]!['revenue'] += (item['price'] ?? 0) * qty;
              } else {
                productStats[name] = {
                  'name': name,
                  'sold': qty,
                  'revenue': (item['price'] ?? 0) * qty,
                };
              }
            }
          }

          final double avgOrderValue = totalOrders > 0 ? totalRevenue / totalOrders : 0;
          final List topProducts = productStats.values.toList()
            ..sort((a, b) => b['sold'].compareTo(a['sold']));

          return SingleChildScrollView(
            child: Column(
              children: [
                _buildSubHeader(context),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildStatsGrid(
                        totalRevenue: totalRevenue,
                        totalOrders: totalOrders,
                        totalProductsSold: totalProductsSold,
                        avgOrderValue: avgOrderValue,
                      ),
                      const SizedBox(height: 24),
                      _buildWeeklySalesCard(),
                      const SizedBox(height: 24),
                      _buildTopProductsCard(topProducts.take(5).toList()),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSubHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      color: Colors.white,
      child: Row(
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sales Reports',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A237E),
                ),
              ),
              Text(
                'Real-time Analytics',
                style: TextStyle(color: Colors.blueGrey, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid({
    required double totalRevenue,
    required int totalOrders,
    required int totalProductsSold,
    required double avgOrderValue,
  }) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.1,
      children: [
        _buildStatCard('Total Revenue', '₱${totalRevenue.toInt()}', Icons.attach_money, '+Real-time', Colors.blue),
        _buildStatCard('Total Orders', '$totalOrders', Icons.shopping_bag_outlined, 'Completed', Colors.orange),
        _buildStatCard('Products Sold', '$totalProductsSold', Icons.inventory_2_outlined, 'Items', Colors.purple),
        _buildStatCard('Avg. Order Value', '₱${avgOrderValue.toInt()}', Icons.people_outline, 'Per Order', Colors.green),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, String trend, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8EFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A237E),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(color: Colors.blueGrey, fontSize: 11),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.trending_up, color: Colors.green, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    trend,
                    style: const TextStyle(
                      color: Colors.green,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklySalesCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8EFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sales Activity',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A237E),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Sales are tracked in real-time as transactions complete.',
            style: TextStyle(color: Colors.blueGrey, fontSize: 12),
          ),
          const SizedBox(height: 40),
          Container(
            height: 100,
            width: double.infinity,
            alignment: Alignment.center,
            child: const Icon(Icons.bar_chart_rounded, size: 80, color: Color(0xFFE8EFFF)),
          ),
        ],
      ),
    );
  }

  Widget _buildTopProductsCard(List topProducts) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8EFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Top Selling Products',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A237E),
            ),
          ),
          const SizedBox(height: 20),
          if (topProducts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text('No completed sales yet.', style: TextStyle(color: Colors.grey)),
            )
          else
            ...topProducts.map((p) => Column(
                  children: [
                    _buildTopProductItem(p['name'], '${p['sold']} units sold', '₱${p['revenue'].toInt()}'),
                    if (p != topProducts.last) const Divider(height: 32, color: Color(0xFFE8EFFF)),
                  ],
                )),
        ],
      ),
    );
  }

  Widget _buildTopProductItem(String name, String sold, String revenue) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Color(0xFF1A237E),
              ),
            ),
            Text(
              sold,
              style: const TextStyle(color: Color(0xFF2E5BFF), fontSize: 12),
            ),
          ],
        ),
        Text(
          revenue,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF2E5BFF),
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
