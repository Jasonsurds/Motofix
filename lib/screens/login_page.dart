import 'package:flutter/material.dart';
import '../widgets/shared/custom_text_field.dart';
import '../widgets/shared/custom_button.dart';
import '../widgets/auth/auth_tab_button.dart';
import '../services/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isLogin = true;
  bool _agreeToTerms = false;
  bool _isLoading = false;

  // Controllers
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  
  final _signUpFirstNameController = TextEditingController();
  final _signUpMiddleNameController = TextEditingController();
  final _signUpLastNameController = TextEditingController();
  final _signUpAddressController = TextEditingController();
  final _signUpEmailController = TextEditingController();
  final _signUpPasswordController = TextEditingController();

  final AuthService _authService = AuthService();

  @override
  void dispose() {
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _signUpFirstNameController.dispose();
    _signUpMiddleNameController.dispose();
    _signUpLastNameController.dispose();
    _signUpAddressController.dispose();
    _signUpEmailController.dispose();
    _signUpPasswordController.dispose();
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

  void _navigateByRole(String role) {
    if (!mounted) return;
    switch (role) {
      case 'admin':
        Navigator.pushNamedAndRemoveUntil(context, '/admin_dashboard', (route) => false);
        break;
      case 'vendor':
        Navigator.pushNamedAndRemoveUntil(context, '/vendor_dashboard', (route) => false);
        break;
      case 'rider':
        Navigator.pushNamedAndRemoveUntil(context, '/rider_dashboard', (route) => false);
        break;
      default:
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
    }
  }

  Future<void> _handleLogin() async {
    final email = _loginEmailController.text.trim();
    final password = _loginPasswordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Please fill in all fields.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final result = await _authService.signIn(email, password);
      if (result['success']) {
        _navigateByRole(result['role']);
      } else {
        _showMessage(result['error']);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleSignUp() async {
    final firstName = _signUpFirstNameController.text.trim();
    final lastName = _signUpLastNameController.text.trim();
    final address = _signUpAddressController.text.trim();
    final email = _signUpEmailController.text.trim();
    final password = _signUpPasswordController.text.trim();

    if (firstName.isEmpty || lastName.isEmpty || address.isEmpty || email.isEmpty || password.isEmpty) {
      _showMessage('Please fill in all required fields.');
      return;
    }

    if (password.length < 6) {
      _showMessage('Password must be at least 6 characters.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final String fullName = '$firstName $lastName';
      final result = await _authService.signUp(
        fullName, 
        email, 
        password, 
        extraData: {
          'firstName': firstName,
          'middleName': _signUpMiddleNameController.text.trim(),
          'lastName': lastName,
          'address': address,
        }
      );
      if (result['success']) {
        _showMessage('Account created successfully!', isError: false);
        _navigateByRole(result['role']);
      } else {
        _showMessage(result['error']);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2E5BFF),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 60),
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.motorcycle, size: 40, color: Colors.blue[900]),
                      ),
                      const SizedBox(height: 16),
                      const Text('MotoFix', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                      const Text('Quality parts for your ride', style: TextStyle(color: Colors.white70, fontSize: 14)),
                      const SizedBox(height: 40),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(color: const Color(0xFFE8EFFF), borderRadius: BorderRadius.circular(12)),
                              child: Row(
                                children: [
                                  Expanded(child: AuthTabButton(text: 'Login', isActive: _isLogin, onTap: () => setState(() => _isLogin = true))),
                                  Expanded(child: AuthTabButton(text: 'Sign Up', isActive: !_isLogin, onTap: () => setState(() => _isLogin = false))),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),
                            if (_isLogin) _buildLoginForm() else _buildSignUpForm(),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Row(
                        children: [
                          Expanded(child: Divider(color: Colors.white30)),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Text('PARTNER WITH US', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                          ),
                          Expanded(child: Divider(color: Colors.white30)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildApplyButton('Vendor', Icons.storefront_outlined, () => Navigator.pushNamed(context, '/apply_vendor')),
                          const SizedBox(width: 16),
                          _buildApplyButton('Rider', Icons.motorcycle_outlined, () => Navigator.pushNamed(context, '/apply_rider')),
                        ],
                      ),
                      const Spacer(),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24.0),
                        child: Text('© 2026 MotoFix. All rights reserved.', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildApplyButton(String label, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(color: Colors.white.withAlpha(30), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white30)),
        child: Row(
          children: [
            Icon(icon, size: 18, color: Colors.white),
            const SizedBox(width: 8),
            Text('Apply as $label', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Email Address', style: TextStyle(color: Color(0xFF2E5BFF), fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        CustomTextField(hintText: 'Enter your email', controller: _loginEmailController, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 24),
        const Text('Password', style: TextStyle(color: Color(0xFF2E5BFF), fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        CustomTextField(hintText: 'Enter your password', isPassword: true, controller: _loginPasswordController),
        const SizedBox(height: 12),
        Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () {}, child: const Text('Forgot Password?'))),
        const SizedBox(height: 24),
        _isLoading ? const Center(child: CircularProgressIndicator(color: Color(0xFF2E5BFF))) : CustomButton(text: 'Login', onPressed: _handleLogin),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Don't have an account?", style: TextStyle(color: Color(0xFF1A1D2D))),
            TextButton(onPressed: () => setState(() => _isLogin = false), child: const Text('Sign Up', style: TextStyle(fontWeight: FontWeight.bold))),
          ],
        ),
      ],
    );
  }

  Widget _buildSignUpForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _buildLabelField('First Name', _signUpFirstNameController)),
            const SizedBox(width: 12),
            Expanded(child: _buildLabelField('Middle Name', _signUpMiddleNameController, hint: 'Optional')),
          ],
        ),
        const SizedBox(height: 16),
        _buildLabelField('Last Name', _signUpLastNameController),
        const SizedBox(height: 16),
        _buildLabelField('Delivery Address', _signUpAddressController, hint: 'Street, City, Province'),
        const SizedBox(height: 16),
        _buildLabelField('Email Address', _signUpEmailController, type: TextInputType.emailAddress),
        const SizedBox(height: 16),
        _buildLabelField('Password', _signUpPasswordController, isPassword: true),
        const SizedBox(height: 24),
        Row(
          children: [
            SizedBox(
              height: 24,
              width: 24,
              child: Checkbox(
                value: _agreeToTerms,
                onChanged: (bool? value) {
                  setState(() {
                    _agreeToTerms = value ?? false;
                  });
                },
                activeColor: const Color(0xFF2E5BFF),
                side: const BorderSide(color: Color(0xFF2E5BFF), width: 2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text('I agree to the Terms and Conditions and Privacy Policy', style: TextStyle(fontSize: 12, color: Colors.blue[900], fontWeight: FontWeight.w500))),
          ],
        ),
        const SizedBox(height: 16),
        _isLoading ? const Center(child: CircularProgressIndicator(color: Color(0xFF2E5BFF))) : CustomButton(text: 'Create Account', onPressed: _agreeToTerms ? _handleSignUp : null),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Already have an account?", style: TextStyle(color: Color(0xFF1A1D2D))),
            TextButton(onPressed: () => setState(() => _isLogin = true), child: const Text('Login', style: TextStyle(fontWeight: FontWeight.bold))),
          ],
        ),
      ],
    );
  }

  Widget _buildLabelField(String label, TextEditingController controller, {String? hint, TextInputType? type, bool isPassword = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF2E5BFF), fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 8),
        CustomTextField(hintText: hint ?? 'Enter $label', controller: controller, keyboardType: type, isPassword: isPassword),
      ],
    );
  }
}
