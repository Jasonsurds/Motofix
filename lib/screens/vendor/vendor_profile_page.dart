import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import '../../widgets/shared/custom_text_field.dart';

class VendorProfilePage extends StatefulWidget {
  const VendorProfilePage({super.key});

  @override
  State<VendorProfilePage> createState() => _VendorProfilePageState();
}

class _VendorProfilePageState extends State<VendorProfilePage> {
  final AuthService _authService = AuthService();

  void _showEditProfileDialog(BuildContext context, Map<String, dynamic> userData) {
    final firstNameController = TextEditingController(text: userData['firstName']);
    final lastNameController = TextEditingController(text: userData['lastName']);
    final phoneController = TextEditingController(text: userData['phone']);
    final addressController = TextEditingController(text: userData['address']);
    final detailsController = TextEditingController(text: userData['details']);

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
              const SizedBox(height: 12),
              CustomTextField(hintText: 'Shop Details', controller: detailsController),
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
                'details': detailsController.text.trim(),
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
    final String vendorId = _authService.currentUser?.uid ?? '';

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(vendorId).snapshots(),
      builder: (context, userSnapshot) {
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final userData = userSnapshot.data?.data() as Map<String, dynamic>? ?? {};

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('orders').where('vendorId', isEqualTo: vendorId).where('status', isEqualTo: 'completed').snapshots(),
          builder: (context, orderSnapshot) {
            final salesCount = orderSnapshot.data?.docs.length ?? 0;

            return StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('products').where('vendorId', isEqualTo: vendorId).snapshots(),
              builder: (context, productSnapshot) {
                final itemsCount = productSnapshot.data?.docs.length ?? 0;

                return Scaffold(
                  backgroundColor: const Color(0xFFF8FAFF),
                  appBar: AppBar(
                    backgroundColor: const Color(0xFF2E5BFF),
                    elevation: 0,
                    title: const Text('Vendor Profile', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back, color: Colors.white)),
                  ),
                  body: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildUserInfoCard(userData),
                        _buildStatsSection(salesCount, itemsCount),
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              _buildMenuItem(Icons.edit_outlined, 'Edit Profile', 'Update your personal details', onTap: () => _showEditProfileDialog(context, userData)),
                              _buildMenuItem(Icons.store_outlined, 'Shop Settings', 'Manage your business info', onTap: () => Navigator.pushNamed(context, '/shop_settings')),
                              _buildMenuItem(Icons.notifications_outlined, 'Notifications', 'App alert preferences', onTap: () => Navigator.pushNamed(context, '/notifications')),
                              _buildMenuItem(Icons.help_outline, 'Help & Support', 'FAQs and technical help', onTap: () => Navigator.pushNamed(context, '/support')),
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
      },
    );
  }

  Widget _buildUserInfoCard(Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFA033FF), Color(0xFF7B1FA2)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.purple.withAlpha(50), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Row(
        children: [
          const CircleAvatar(radius: 30, backgroundColor: Colors.white24, child: Icon(Icons.person, color: Colors.white, size: 30)),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['fullName'] ?? 'Vendor Name', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                Text(data['email'] ?? 'No Email', style: TextStyle(color: Colors.white.withAlpha(200), fontSize: 14)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(8)),
                  child: Text(data['role']?.toUpperCase() ?? 'VENDOR', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(int sales, int items) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE8EFFF))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem('Rating', '5.0 ⭐'),
          _buildStatDivider(),
          _buildStatItem('Sales', '$sales'),
          _buildStatDivider(),
          _buildStatItem('Items', '$items'),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFA033FF))),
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
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFFF3E5F5), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: const Color(0xFFA033FF), size: 20)),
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
