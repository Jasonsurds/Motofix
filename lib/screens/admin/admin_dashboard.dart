import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';
import 'admin_reports_page.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E5BFF),
        elevation: 0,
        title: const Text(
          'MotoFix',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await authService.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
              }
            },
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            tooltip: 'Logout',
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded, color: Colors.white)),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDynamicStatsGrid(),
                  const SizedBox(height: 32),
                  const Text(
                    'Management',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
                  ),
                  const SizedBox(height: 16),
                  _buildManagementRow(context),
                  const SizedBox(height: 12),
                  _buildManagementSecondaryRow(context),
                  const SizedBox(height: 32),
                  const Text(
                    'Recent Activity',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
                  ),
                  const SizedBox(height: 16),
                  _buildDynamicActivityList(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF2E5BFF), Color(0xFF1A237E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.blue.withAlpha(50), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Admin Dashboard', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('System Overview & Management', style: TextStyle(color: Colors.white.withAlpha(200), fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildDynamicStatsGrid() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('orders').snapshots(),
      builder: (context, ordersSnapshot) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('products').snapshots(),
          builder: (context, productsSnapshot) {
            return StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('users').snapshots(),
              builder: (context, usersSnapshot) {
                final orders = ordersSnapshot.data?.docs ?? [];
                final productsCount = productsSnapshot.data?.docs.length ?? 0;
                final users = usersSnapshot.data?.docs ?? [];
                
                final activeOrders = orders.where((doc) => (doc.data() as Map)['status'] != 'completed').length;
                final totalUsers = users.length;
                final activeRiders = users.where((doc) => (doc.data() as Map)['role'] == 'rider').length;
                
                final String todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
                final completedOrders = orders.where((doc) => (doc.data() as Map)['status'] == 'completed');
                
                final revenueToday = completedOrders
                    .where((doc) => (doc.data() as Map)['date'] == todayDate)
                    .fold(0.0, (sum, doc) => sum + ((doc.data() as Map)['totalAmount'] ?? 0).toDouble());

                // 10% Commission on all completed orders
                final totalCommission = completedOrders
                    .fold(0.0, (sum, doc) => sum + (((doc.data() as Map)['totalAmount'] ?? 0) * 0.10));

                return GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.4,
                  children: [
                    _buildStatCard('$totalUsers', 'Total Users', Icons.people_alt_outlined, const Color(0xFF2E5BFF)),
                    _buildStatCard('₱${totalCommission.toInt()}', 'Admin Commission', Icons.account_balance_wallet_outlined, const Color(0xFF00C853)),
                    _buildStatCard('$activeOrders', 'Active Orders', Icons.shopping_bag_outlined, const Color(0xFFA033FF)),
                    _buildStatCard('$productsCount', 'Total Products', Icons.inventory_2_outlined, const Color(0xFF00BFA5)),
                    _buildStatCard('₱${revenueToday.toInt()}', 'Revenue Today', Icons.monetization_on_outlined, const Color(0xFFFF9100)),
                    _buildStatCard('$activeRiders', 'Active Riders', Icons.motorcycle_outlined, const Color(0xFFFF5252)),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(30), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withAlpha(20), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
              Text(label, style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade400)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildManagementRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildManagementCard(
            context,
            'Manage Users',
            Icons.manage_accounts_outlined,
            onTap: () => Navigator.pushNamed(context, '/manage_users'),
          ),
        ),
      ],
    );
  }

  Widget _buildManagementSecondaryRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('applications').where('status', isEqualTo: 'pending').snapshots(),
            builder: (context, snapshot) {
              final count = snapshot.hasData ? snapshot.data!.docs.length : 0;
              return _buildManagementCard(
                context,
                'Approvals',
                Icons.assignment_turned_in_outlined,
                badge: count > 0 ? '$count' : null,
                onTap: () => Navigator.pushNamed(context, '/approvals'),
              );
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(child: _buildReportsCard(context)),
      ],
    );
  }

  Widget _buildManagementCard(BuildContext context, String title, IconData icon, {String? badge, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.blue.withAlpha(30))),
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Column(
              children: [
                Icon(icon, color: const Color(0xFF2E5BFF), size: 28),
                const SizedBox(height: 8),
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
              ],
            ),
            if (badge != null)
              Positioned(
                top: -8,
                right: 40,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(color: Color(0xFFFF9100), shape: BoxShape.circle),
                  child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportsCard(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminReportsPage())),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        width: double.infinity,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.blue.withAlpha(30))),
        child: const Column(
          children: [
            Icon(Icons.trending_up_rounded, color: Color(0xFF2E5BFF), size: 28),
            SizedBox(height: 8),
            Text('Reports', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicActivityList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('orders').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        
        final orders = snapshot.data?.docs ?? [];
        
        // Sort locally by date and time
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
        
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: recentOrders.length,
          itemBuilder: (context, index) {
            final data = recentOrders[index].data() as Map;
            final String orderId = data['id'] ?? 'Unknown';
            final String status = data['status'] ?? 'pending';
            
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.blue.withAlpha(20))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Order $orderId status updated to $status', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF1A237E))),
                  const SizedBox(height: 4),
                  Text('${data['date']} • ${data['time']}', style: TextStyle(fontSize: 12, color: Colors.blue.shade300)),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
