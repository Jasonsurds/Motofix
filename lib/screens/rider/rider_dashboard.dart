import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../providers/vendor_orders_provider.dart';
import 'delivery_history_page.dart';
import 'rider_profile_page.dart';

class RiderDashboard extends StatelessWidget {
  const RiderDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<VendorOrdersProvider>(context, listen: false);
    final user = FirebaseAuth.instance.currentUser;
    final String currentRiderId = user?.uid ?? '';
    final String todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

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
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded, color: Colors.white)),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<List<VendorOrder>>(
        stream: orderProvider.getOrdersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final allOrders = snapshot.data ?? [];
          
          // Filter for THIS rider's assignments (active)
          final myAssignments = allOrders.where((order) => 
            order.riderId == currentRiderId && 
            (order.status == VendorOrderStatus.delivering || order.status == VendorOrderStatus.ready)
          ).toList();

          // Filter for THIS rider's completed orders (total history)
          final myHistory = allOrders.where((order) => 
            order.riderId == currentRiderId && 
            (order.status == VendorOrderStatus.completed || order.status == VendorOrderStatus.delivered)
          ).toList();

          // Filter for THIS rider's completed orders today
          final completedToday = myHistory.where((order) => order.date == todayDate).toList();
          final double earningsToday = completedToday.length * 50.0;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderCard(context),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTopStatsRow(myAssignments.length, completedToday.length, earningsToday),
                      const SizedBox(height: 16),
                      _buildHistoryTodayRow(context, myHistory.length, earningsToday),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'My Assignments',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
                          ),
                          Text(
                            '${myAssignments.length} deliveries',
                            style: TextStyle(fontSize: 14, color: Colors.blue.shade700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildAssignmentList(context, myAssignments, orderProvider),
                      const SizedBox(height: 32),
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

  Widget _buildHeaderCard(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF00C853), Color(0xFF009624)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.green.withAlpha(50), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Rider Dashboard', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Manage your deliveries', style: TextStyle(color: Colors.white.withAlpha(200), fontSize: 14)),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RiderProfilePage())),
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

  Widget _buildTopStatsRow(int activeCount, int completedCount, double earnings) {
    return Row(
      children: [
        Expanded(child: _buildSmallStatCard('$activeCount', 'Active Deliveries', Icons.near_me_outlined, const Color(0xFF2E5BFF))),
        const SizedBox(width: 12),
        Expanded(child: _buildSmallStatCard('$completedCount', 'Completed Today', Icons.check_circle_outline_rounded, const Color(0xFF00C853))),
        const SizedBox(width: 12),
        Expanded(child: _buildSmallStatCard('₱${earnings.toInt()}', 'Earnings Today', Icons.trending_up_rounded, const Color(0xFFA033FF))),
      ],
    );
  }

  Widget _buildSmallStatCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withAlpha(30), width: 1.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
          Text(label, style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _buildHistoryTodayRow(BuildContext context, int historyCount, double earningsToday) {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DeliveryHistoryPage())),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.blue.withAlpha(30))),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.green.withAlpha(20), shape: BoxShape.circle),
                    child: const Icon(Icons.history, color: Color(0xFF00C853), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('History', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
                      Text('$historyCount total', style: TextStyle(fontSize: 12, color: Colors.blue.shade600)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 5,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF2E5BFF), Color(0xFF1A237E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Today', style: TextStyle(fontSize: 12, color: Colors.white70)),
                Text('₱${earningsToday.toInt()}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAssignmentList(BuildContext context, List<VendorOrder> assignments, VendorOrdersProvider provider) {
    if (assignments.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text('No active assignments found.', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: assignments.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        return _buildAssignmentCard(context, assignments[index], provider);
      },
    );
  }

  Widget _buildAssignmentCard(BuildContext context, VendorOrder order, VendorOrdersProvider provider) {
    final bool isReady = order.status == VendorOrderStatus.ready;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.withAlpha(30)),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(order.id, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (isReady ? Colors.orange : Colors.blue).withAlpha(20),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  isReady ? 'PENDING ACCEPTANCE' : 'IN TRANSIT',
                  style: TextStyle(color: isReady ? Colors.orange : Colors.blue, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(order.customerName, style: TextStyle(color: Colors.blue.shade700, fontSize: 14)),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 16, color: Colors.blue.shade300),
              const SizedBox(width: 4),
              const Expanded(child: Text('Customer Address', style: TextStyle(fontSize: 13, color: Colors.grey))),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    if (isReady) {
                      provider.acceptOrder(order.id);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order Accepted!')));
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opening Navigation...')));
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isReady ? const Color(0xFF2E5BFF) : const Color(0xFF00C853),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(isReady ? 'Accept & Pick Up' : 'Navigate', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              if (!isReady) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => provider.updateOrderStatus(order.id, VendorOrderStatus.delivered),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Complete', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
