import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

/// A one-time utility screen to create the initial admin account.
/// Navigate here temporarily, create the admin, then remove this route.
class SeedAdminPage extends StatefulWidget {
  const SeedAdminPage({super.key});

  @override
  State<SeedAdminPage> createState() => _SeedAdminPageState();
}

class _SeedAdminPageState extends State<SeedAdminPage> {
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  String _statusMessage = '';

  Future<void> _createAdmin() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Creating admin account...';
    });

    // ========================================
    // CHANGE THESE TO YOUR DESIRED CREDENTIALS
    // ========================================
    const adminName = 'MotoFix Admin';
    const adminEmail = 'admin@motofix.com';
    const adminPassword = 'admin123456';

    final result = await _authService.createAdminAccount(
      adminName,
      adminEmail,
      adminPassword,
    );

    setState(() {
      _isLoading = false;
      if (result['success']) {
        _statusMessage =
            '✅ Admin account created!\n\nEmail: $adminEmail\nPassword: $adminPassword\n\nYou can now login with these credentials.';
      } else {
        _statusMessage = '❌ Error: ${result['error']}';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1D2D),
        title: const Text('Seed Admin Account',
            style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.admin_panel_settings_rounded,
                size: 80,
                color: Color(0xFF2E5BFF),
              ),
              const SizedBox(height: 24),
              const Text(
                'Create Admin Account',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'This will create an admin account in Firebase.\nOnly run this once.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 32),
              if (_isLoading)
                const CircularProgressIndicator(color: Color(0xFF2E5BFF))
              else
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _createAdmin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E5BFF),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Create Admin Account',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              if (_statusMessage.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1D2D),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _statusMessage.contains('✅')
                          ? Colors.green.withAlpha(100)
                          : Colors.red.withAlpha(100),
                    ),
                  ),
                  child: Text(
                    _statusMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _statusMessage.contains('✅')
                          ? Colors.green[300]
                          : Colors.red[300],
                      fontSize: 14,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
