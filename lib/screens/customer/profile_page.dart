import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import '../../widgets/shared/custom_text_field.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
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
              CustomTextField(hintText: 'Delivery Address', controller: addressController),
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
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(_authService.currentUser?.uid).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final userData = snapshot.data?.data() as Map<String, dynamic>? ?? {};

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFF),
          body: CustomScrollView(
            slivers: [
              _buildSliverAppBar(userData),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      _buildUserInfoTile(userData),
                      const SizedBox(height: 24),
                      _buildMenuSection(context, userData),
                      const SizedBox(height: 40),
                      _buildLogoutButton(context),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSliverAppBar(Map<String, dynamic> data) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: const Color(0xFF2E5BFF),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF2E5BFF), Color(0xFF1A237E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                const CircleAvatar(radius: 40, backgroundColor: Colors.white24, child: Icon(Icons.person, color: Colors.white, size: 40)),
                const SizedBox(height: 12),
                Text(data['fullName'] ?? 'Customer', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUserInfoTile(Map<String, dynamic> data) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE8EFFF))),
      child: Column(
        children: [
          _buildInfoRow(Icons.email_outlined, 'Email', data['email'] ?? 'Not provided'),
          const Divider(height: 24),
          _buildInfoRow(Icons.phone_outlined, 'Phone', data['phone'] ?? 'Not provided'),
          const Divider(height: 24),
          _buildInfoRow(Icons.location_on_outlined, 'Address', data['address'] ?? 'Not provided'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF2E5BFF), size: 20),
        const SizedBox(width: 16),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
        ]),
      ],
    );
  }

  Widget _buildMenuSection(BuildContext context, Map<String, dynamic> userData) {
    return Column(
      children: [
        _buildMenuItem(Icons.edit_outlined, 'Edit Profile', 'Update your personal info', onTap: () => _showEditProfileDialog(context, userData)),
        _buildMenuItem(Icons.shopping_bag_outlined, 'My Orders', 'Check order status', onTap: () => Navigator.pushReplacementNamed(context, '/home')),
        _buildMenuItem(Icons.notifications_outlined, 'Notifications', 'App alert preferences', onTap: () => Navigator.pushNamed(context, '/notifications')),
        _buildMenuItem(Icons.help_outline, 'Help Center', 'FAQs and Support', onTap: () => Navigator.pushNamed(context, '/support')),
      ],
    );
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
