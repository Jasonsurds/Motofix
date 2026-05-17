import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../widgets/vendor/vendor_stat_card.dart';
import '../../widgets/vendor/vendor_action_card.dart';
import '../../widgets/shared/order_card.dart';
import '../../services/auth_service.dart';
import '../../widgets/shared/notification_badge.dart';
import 'upload_product_page.dart';
import 'order_management_page.dart';
import 'inventory_page.dart';
import 'reports_page.dart';
import 'vendor_profile_page.dart';

class VendorDashboard extends StatelessWidget {
  const VendorDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    final String currentVendorId = authService.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF2E5BFF),
        elevation: 0,
        title: const Text(
          'MotoFix',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24),
        ),
        actions: [
          const NotificationBadge(),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(context),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  _buildDynamicStatsGrid(currentVendorId),
                  const SizedBox(height: 24),
                  _buildActionGrid(context, currentVendorId),
                  const SizedBox(height: 32),
                  const Text(
                    'Recent Orders',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
                  ),
                  const SizedBox(height: 16),
                  _buildRecentOrders(currentVendorId),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicStatsGrid(String vendorId) {
    return Column(
      children: [
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('orders').where('vendorId', isEqualTo: vendorId).snapshots(),
          builder: (context, orderSnapshot) {
            return StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('products').where('vendorId', isEqualTo: vendorId).snapshots(),
              builder: (context, productSnapshot) {
                final orders = orderSnapshot.data?.docs ?? [];
                final products = productSnapshot.data?.docs ?? [];

                // 1. Pending Orders
                final pendingCount = orders.where((doc) => doc['status'] == 'pending').length;

                // 2. Total Products
                final totalProducts = products.length;

                // 3. Today Sales
                double todaySales = 0;
                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);
                for (var doc in orders) {
                  final data = doc.data() as Map<String, dynamic>;
                  if (data['status'] == 'completed') {
                    final timestamp = data['createdAt'] != null ? (data['createdAt'] as Timestamp).toDate() : null;
                    if (timestamp != null && timestamp.isAfter(today)) {
                      todaySales += (data['totalAmount'] ?? 0).toDouble();
                    } else if (data['date'] == DateFormat('yyyy-MM-dd').format(now)) {
                      todaySales += (data['totalAmount'] ?? 0).toDouble();
                    }
                  }
                }

                // 4. Low Stock
                final lowStockCount = products.where((doc) {
                  final stock = doc['stock'] ?? 0;
                  return stock > 0 && stock <= 5;
                }).length;

                return GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.3,
                  children: [
                    VendorStatCard(
                      label: 'Pending Orders',
                      value: '$pendingCount',
                      icon: Icons.shopping_bag_outlined,
                      color: const Color(0xFF2E5BFF),
                    ),
                    VendorStatCard(
                      label: 'Total Products',
                      value: '$totalProducts',
                      icon: Icons.inventory_2_outlined,
                      color: const Color(0xFFA033FF),
                    ),
                    VendorStatCard(
                      label: 'Today Sales',
                      value: '₱${todaySales.toInt()}',
                      icon: Icons.account_balance_wallet_outlined,
                      color: const Color(0xFF00C853),
                    ),
                    VendorStatCard(
                      label: 'Low Stock',
                      value: '$lowStockCount',
                      icon: Icons.notifications_active_outlined,
                      color: const Color(0xFFFF5252),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecentOrders(String vendorId) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .where('vendorId', isEqualTo: vendorId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final orders = snapshot.data?.docs ?? [];

        if (orders.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: Text('No recent orders found.', style: TextStyle(color: Colors.grey)),
            ),
          );
        }

        // Sort orders manually since createdAt might be missing
        final sortedOrders = List<QueryDocumentSnapshot>.from(orders);
        sortedOrders.sort((a, b) {
          final dataA = a.data() as Map<String, dynamic>;
          final dataB = b.data() as Map<String, dynamic>;
          final dateA = dataA['date'] ?? '';
          final timeA = dataA['time'] ?? '';
          final dateB = dataB['date'] ?? '';
          final timeB = dataB['time'] ?? '';
          return '$dateB $timeB'.compareTo('$dateA $timeA');
        });

        final recentOrders = sortedOrders.take(5).toList();

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: recentOrders.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final data = recentOrders[index].data() as Map<String, dynamic>;
            return OrderCard(
              orderId: recentOrders[index].id,
              customerName: data['customerName'] ?? 'Customer',
              itemsCount: '${(data['items'] as List?)?.length ?? 0} items',
              totalPrice: '₱${data['totalAmount']}',
              status: data['status'] ?? 'pending',
            );
          },
        );
      },
    );
  }

  Widget _buildHeaderCard(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFA033FF), Color(0xFF7B1FA2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.purple.withAlpha(50), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Vendor Dashboard', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Manage your inventory and orders', style: TextStyle(color: Colors.white.withAlpha(200), fontSize: 14)),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VendorProfilePage())),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white.withAlpha(50), shape: BoxShape.circle),
              child: const Icon(Icons.person_outline_rounded, color: Colors.white, size: 30),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionGrid(BuildContext context, String vendorId) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('orders').where('vendorId', isEqualTo: vendorId).snapshots(),
      builder: (context, snapshot) {
        int pendingCount = 0;
        if (snapshot.hasData) {
          pendingCount = snapshot.data!.docs.where((doc) => doc['status'] == 'pending').length;
        }

        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 2.2,
          children: [
            VendorActionCard(
              title: 'Upload Product',
              icon: Icons.upload_rounded,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadProductPage())),
            ),
            VendorActionCard(
              title: 'Inventory',
              icon: Icons.inventory_2_rounded,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryPage())),
            ),
            VendorActionCard(
              title: 'Orders',
              icon: Icons.local_mall_rounded,
              badgeCount: pendingCount,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderManagementPage())),
            ),
            VendorActionCard(
              title: 'Reports',
              icon: Icons.bar_chart_rounded,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsPage())),
            ),
          ],
        );
      },
    );
  }
}
