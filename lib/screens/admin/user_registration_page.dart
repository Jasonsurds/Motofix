import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../widgets/shared/custom_text_field.dart';
import '../../widgets/shared/custom_button.dart';

class UserRegistrationPage extends StatefulWidget {
  const UserRegistrationPage({super.key});

  @override
  State<UserRegistrationPage> createState() => _UserRegistrationPageState();
}

class _UserRegistrationPageState extends State<UserRegistrationPage> {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  String _selectedRole = 'vendor';
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red[400] : Colors.green[400],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _handleRegister() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showMessage('Please fill in all fields.');
      return;
    }

    if (password.length < 6) {
      _showMessage('Password must be at least 6 characters.');
      return;
    }

    setState(() => _isLoading = true);

    final result = await _authService.createRoleAccount(
      fullName: name,
      email: email,
      password: password,
      role: _selectedRole,
    );

    setState(() => _isLoading = false);

    if (result['success']) {
      _showMessage('${_selectedRole.toUpperCase()} account created successfully!', isError: false);
      _nameController.clear();
      _emailController.clear();
      _passwordController.clear();
    } else {
      _showMessage(result['error']);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E5BFF),
        elevation: 0,
        title: const Text('Register User', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Account Details',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A237E),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create a new Vendor or Rider account.',
              style: TextStyle(color: Colors.blueGrey[400], fontSize: 16),
            ),
            const SizedBox(height: 32),
            
            const Text('User Role', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2E5BFF))),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildRoleOption('vendor', 'Vendor', Icons.storefront_outlined),
                const SizedBox(width: 16),
                _buildRoleOption('rider', 'Rider', Icons.motorcycle_outlined),
              ],
            ),
            
            const SizedBox(height: 32),
            const Text('Full Name', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2E5BFF))),
            const SizedBox(height: 8),
            CustomTextField(hintText: 'Enter full name', controller: _nameController),
            
            const SizedBox(height: 24),
            const Text('Email Address', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2E5BFF))),
            const SizedBox(height: 8),
            CustomTextField(hintText: 'Enter email address', controller: _emailController, keyboardType: TextInputType.emailAddress),
            
            const SizedBox(height: 24),
            const Text('Password', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2E5BFF))),
            const SizedBox(height: 8),
            CustomTextField(hintText: 'Enter password', controller: _passwordController, isPassword: true),
            
            const SizedBox(height: 40),
            _isLoading 
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF2E5BFF)))
              : CustomButton(text: 'Register Account', onPressed: _handleRegister),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleOption(String role, String label, IconData icon) {
    bool isSelected = _selectedRole == role;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedRole = role),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF2E5BFF) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isSelected ? const Color(0xFF2E5BFF) : const Color(0xFFD0E0FF)),
            boxShadow: isSelected ? [BoxShadow(color: const Color(0xFF2E5BFF).withAlpha(51), blurRadius: 10, offset: const Offset(0, 4))] : [],
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.white : const Color(0xFF2E5BFF), size: 32),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF1A237E),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
