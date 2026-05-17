import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    final String currentUserId = authService.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E5BFF),
        elevation: 0,
        title: const Text('Notifications', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back, color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () async {
              final unreadDocs = await FirebaseFirestore.instance
                  .collection('notifications')
                  .where('userId', isEqualTo: currentUserId)
                  .where('isRead', isEqualTo: false)
                  .get();
              
              final batch = FirebaseFirestore.instance.batch();
              for (var doc in unreadDocs.docs) {
                batch.update(doc.reference, {'isRead': true});
              }
              await batch.commit();
              
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All notifications marked as read.')));
              }
            },
            child: const Text('Mark all as read', style: TextStyle(color: Colors.white, fontSize: 12)),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('notifications')
            .where('userId', isEqualTo: currentUserId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            debugPrint('Error loading notifications: ${snapshot.error}');
          }

          var notifications = snapshot.data?.docs.toList() ?? [];

          // Sort locally to avoid Firestore composite index requirements
          notifications.sort((a, b) {
            final dataA = a.data() as Map<String, dynamic>;
            final dataB = b.data() as Map<String, dynamic>;
            final timeA = dataA['timestamp'] as Timestamp?;
            final timeB = dataB['timestamp'] as Timestamp?;
            
            // Put null timestamps (newly added) at the top
            if (timeA == null && timeB == null) return 0;
            if (timeA == null) return -1;
            if (timeB == null) return 1;
            
            return timeB.compareTo(timeA); // Descending order
          });

          if (notifications.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final data = notifications[index].data() as Map<String, dynamic>;
              return _buildNotificationCard(data);
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none_outlined, size: 80, color: Colors.blueGrey[100]),
          const SizedBox(height: 16),
          Text('No notifications yet', style: TextStyle(color: Colors.blueGrey[300], fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('We\'ll notify you when something important happens.', style: TextStyle(color: Colors.blueGrey[200], fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> data) {
    final String type = data['type'] ?? 'info';
    IconData icon;
    Color color;

    switch (type) {
      case 'order':
        icon = Icons.shopping_bag_outlined;
        color = const Color(0xFF2E5BFF);
        break;
      case 'payment':
        icon = Icons.payments_outlined;
        color = const Color(0xFF00C853);
        break;
      case 'promo':
        icon = Icons.local_offer_outlined;
        color = const Color(0xFFFF9100);
        break;
      default:
        icon = Icons.notifications_active_outlined;
        color = Colors.blueGrey;
    }

    final bool isRead = data['isRead'] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isRead ? Colors.white : const Color(0xFFF0F4FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isRead ? const Color(0xFFE8EFFF) : const Color(0xFFD0E0FF)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withAlpha(20), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(data['title'] ?? 'Notification', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isRead ? const Color(0xFF1A237E) : const Color(0xFF2E5BFF))),
                    if (!isRead) Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF2E5BFF), shape: BoxShape.circle)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(data['message'] ?? '', style: const TextStyle(fontSize: 13, color: Colors.blueGrey)),
                const SizedBox(height: 8),
                Text('Just now', style: TextStyle(fontSize: 11, color: Colors.blueGrey[300])),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
