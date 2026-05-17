import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import '../../widgets/shared/custom_text_field.dart';

class RiderProfilePage extends StatefulWidget {
  const RiderProfilePage({super.key});

  @override
  State<RiderProfilePage> createState() => _RiderProfilePageState();
}

class _RiderProfilePageState extends State<RiderProfilePage> {
  final AuthService _authService = AuthService();

  void _showEditProfileDialog(BuildContext context, Map<String, dynamic> userData) {
    final firstNameController = TextEditingController(text: userData['firstName']);
    final lastNameController = TextEditingController(text: userData['lastName']);
    final phoneController = TextEditingController(text: userData['phone']);
    final addressController = TextEditingController(text: userData['address']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(hintText: 'First Name', controller: firstNameController),
              const SizedBox(height: 12),
              CustomTextField(hintText: 'Last Name', controller: lastNameController),
              const SizedBox(height: 12),
              CustomTextField(hintText: 'Phone', controller: phoneController, keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              CustomTextField(hintText: 'Address', controller: addressController),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('users').doc(_authService.currentUser?.uid).update({
                'firstName': firstNameController.text.trim(),
                'lastName': lastNameController.text.trim(),
                'fullName': '${firstNameController.text.trim()} ${lastNameController.text.trim()}',
                'phone': phoneController.text.trim(),
                'address': addressController.text.trim(),
              });
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String riderId = _authService.currentUser?.uid ?? '';

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(riderId).snapshots(),
      builder: (context, userSnapshot) {
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final userData = userSnapshot.data?.data() as Map<String, dynamic>? ?? {};

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('orders')
              .where('riderId', isEqualTo: riderId)
              .where('status', isEqualTo: 'completed')
              .snapshots(),
          builder: (context, orderSnapshot) {
            final completedOrders = orderSnapshot.data?.docs.length ?? 0;
            
            // Calculate "Joined" time
            String joinedText = 'Recently';
            final Timestamp? createdAt = userData['createdAt'] as Timestamp?;
            if (createdAt != null) {
              final difference = DateTime.now().difference(createdAt.toDate());
              if (difference.inDays > 30) {
                joinedText = '${(difference.inDays / 30).floor()}m ago';
              } else if (difference.inDays > 0) {
                joinedText = '${difference.inDays}d ago';
              } else {
                joinedText = 'Today';
              }
            }

            return Scaffold(
              backgroundColor: const Color(0xFFF8FAFF),
              appBar: AppBar(
                backgroundColor: const Color(0xFF2E5BFF),
                elevation: 0,
                title: const Text('Rider Profile', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back, color: Colors.white)),
              ),
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildUserInfoCard(userData),
                    _buildStatsSection(completedOrders, joinedText),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          _buildMenuItem(Icons.edit_outlined, 'Edit Profile', 'Update your name and contact info', onTap: () => _showEditProfileDialog(context, userData)),
                          _buildMenuItem(Icons.motorcycle_outlined, 'Vehicle Details', 'Manage your plate number and model'),
                          _buildMenuItem(Icons.notifications_outlined, 'Notifications', 'Delivery alert preferences', onTap: () => Navigator.pushNamed(context, '/notifications')),
                          _buildMenuItem(Icons.help_outline, 'Support', 'Contact help and FAQs', onTap: () => Navigator.pushNamed(context, '/support')),
                          const SizedBox(height: 32),
                          _buildLogoutButton(context),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildUserInfoCard(Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF2E5BFF), Color(0xFF1A237E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.blue.withAlpha(50), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Row(
        children: [
          const CircleAvatar(radius: 30, backgroundColor: Colors.white24, child: Icon(Icons.delivery_dining, color: Colors.white, size: 30)),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['fullName'] ?? 'Rider Name', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                Text(data['email'] ?? 'No Email', style: TextStyle(color: Colors.white.withAlpha(200), fontSize: 14)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(8)),
                  child: const Text('RIDER', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(int deliveries, String joined) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE8EFFF))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem('Rating', '5.0 ⭐'),
          _buildStatDivider(),
          _buildStatItem('Deliveries', '$deliveries'),
          _buildStatDivider(),
          _buildStatItem('Joined', joined),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2E5BFF))),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
      ],
    );
  }

  Widget _buildStatDivider() {
    return Container(height: 30, width: 1, color: const Color(0xFFE8EFFF));
  }

  Widget _buildMenuItem(IconData icon, String title, String subtitle, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE8EFFF))),
        child: Row(
          children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFFE8EFFF), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: const Color(0xFF2E5BFF), size: 20)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1A237E))),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
              ]),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () async {
          await _authService.signOut();
          if (context.mounted) Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
        },
        icon: const Icon(Icons.logout, color: Colors.red),
        label: const Text('Logout', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), side: const BorderSide(color: Colors.red), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
      ),
    );
  }
}
