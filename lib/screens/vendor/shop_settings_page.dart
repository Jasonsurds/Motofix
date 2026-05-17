import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import '../../widgets/shared/custom_text_field.dart';
import '../../widgets/shared/custom_button.dart';

class ShopSettingsPage extends StatefulWidget {
  const ShopSettingsPage({super.key});

  @override
  State<ShopSettingsPage> createState() => _ShopSettingsPageState();
}

class _ShopSettingsPageState extends State<ShopSettingsPage> {
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  final _shopNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadShopData();
  }

  Future<void> _loadShopData() async {
    setState(() => _isLoading = true);
    final doc = await FirebaseFirestore.instance.collection('users').doc(_authService.currentUser?.uid).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      _shopNameController.text = data['fullName'] ?? ''; // Shop name is stored as fullName for vendors
      _descriptionController.text = data['details'] ?? '';
      _phoneController.text = data['phone'] ?? '';
      _addressController.text = data['address'] ?? '';
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveSettings() async {
    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance.collection('users').doc(_authService.currentUser?.uid).update({
        'fullName': _shopNameController.text.trim(),
        'details': _descriptionController.text.trim(),
        'phone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Shop settings updated successfully!'), backgroundColor: Colors.green));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E5BFF),
        elevation: 0,
        title: const Text('Shop Settings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back, color: Colors.white)),
      ),
      body: _isLoading && _shopNameController.text.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Manage your business information visible to customers.', style: TextStyle(color: Colors.blueGrey, fontSize: 14)),
                  const SizedBox(height: 32),
                  const Text('Shop Name', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
                  const SizedBox(height: 8),
                  CustomTextField(hintText: 'e.g. MotoParts Central', controller: _shopNameController),
                  const SizedBox(height: 24),
                  const Text('Shop Description', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
                  const SizedBox(height: 8),
                  CustomTextField(hintText: 'Describe your shop and services', controller: _descriptionController, maxLines: 3),
                  const SizedBox(height: 24),
                  const Text('Contact Number', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
                  const SizedBox(height: 8),
                  CustomTextField(hintText: 'e.g. 0912 345 6789', controller: _phoneController, keyboardType: TextInputType.phone),
                  const SizedBox(height: 24),
                  const Text('Business Address', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
                  const SizedBox(height: 8),
                  CustomTextField(hintText: 'Street, City, Province', controller: _addressController),
                  const SizedBox(height: 40),
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : CustomButton(text: 'Save Changes', onPressed: _saveSettings),
                ],
              ),
            ),
    );
  }
}
