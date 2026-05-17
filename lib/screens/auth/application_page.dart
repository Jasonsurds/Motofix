import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:image_picker/image_picker.dart';
import '../../widgets/shared/custom_text_field.dart';
import '../../widgets/shared/custom_button.dart';

class ApplicationPage extends StatefulWidget {
  final String role; // 'vendor' or 'rider'
  const ApplicationPage({super.key, required this.role});

  @override
  State<ApplicationPage> createState() => _ApplicationPageState();
}

class _ApplicationPageState extends State<ApplicationPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _middleNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _detailsController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  XFile? _doc1; // Business Permit / Driver's License
  XFile? _doc2; // Valid ID / OR/CR

  bool _isLoading = false;
  bool _agreeToTerms = false;
  final ImagePicker _picker = ImagePicker();

  // Cloudinary Configuration
  final cloudinary = CloudinaryPublic(
    'dwsodgp5x',
    'ztew2uek',
    cache: false,
  );

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _detailsController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(int docIndex) async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (image != null) {
      setState(() {
        if (docIndex == 1)
          _doc1 = image;
        else
          _doc2 = image;
      });
    }
  }

  Future<String?> _uploadFile(XFile file, String folder) async {
    try {
      CloudinaryResponse response;
      if (kIsWeb) {
        response = await cloudinary.uploadFile(
          CloudinaryFile.fromBytesData(
            await file.readAsBytes(),
            identifier: file.name,
            folder: 'motofix/applications/$folder',
            resourceType: CloudinaryResourceType.Image,
          ),
        );
      } else {
        response = await cloudinary.uploadFile(
          CloudinaryFile.fromFile(
            file.path,
            folder: 'motofix/applications/$folder',
            resourceType: CloudinaryResourceType.Image,
          ),
        );
      }
      return response.secureUrl;
    } catch (e) {
      debugPrint('Cloudinary Upload error: $e');
      return null;
    }
  }

  Future<void> _submitApplication() async {
    if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please agree to the Terms and Conditions')),
      );
      return;
    }

    if (_firstNameController.text.isEmpty ||
        _lastNameController.text.isEmpty ||
        _addressController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required fields')),
      );
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }

    if (_passwordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must be at least 6 characters')),
      );
      return;
    }

    if (_doc1 == null || _doc2 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload both required documents')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final doc1Url = await _uploadFile(_doc1!, widget.role);
      final doc2Url = await _uploadFile(_doc2!, widget.role);

      if (doc1Url == null || doc2Url == null) {
        throw Exception('Failed to upload documents.');
      }

      await FirebaseFirestore.instance.collection('applications').add({
        'firstName': _firstNameController.text.trim(),
        'middleName': _middleNameController.text.trim(),
        'lastName': _lastNameController.text.trim(),
        'fullName': '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}',
        'address': _addressController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'details': _detailsController.text.trim(),
        'password': _passwordController.text,
        'doc1Url': doc1Url,
        'doc2Url': doc2Url,
        'role': widget.role,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('Application Submitted!'),
            content: const Text('Thank you for applying. Our admin team will review your application soon.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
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
    final bool isVendor = widget.role == 'vendor';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E5BFF),
        elevation: 0,
        title: Text('Apply as ${widget.role[0].toUpperCase()}${widget.role.substring(1)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Join the MotoFix Team', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(isVendor ? 0xFF1A237E : 0xFF004D40))),
              const SizedBox(height: 8),
              Text('Please provide your details and documents below.', style: TextStyle(color: Colors.blueGrey[400], fontSize: 16)),
              const SizedBox(height: 32),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('First Name', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        CustomTextField(hintText: 'First Name', controller: _firstNameController),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Middle Name', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        CustomTextField(hintText: 'Optional', controller: _middleNameController),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text('Last Name', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              CustomTextField(hintText: 'Last Name', controller: _lastNameController),

              const SizedBox(height: 24),
              const Text('Home Address', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              CustomTextField(hintText: 'Street, Barangay, City, Province', controller: _addressController),

              const SizedBox(height: 24),
              const Text('Email Address', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              CustomTextField(hintText: 'Enter your email', controller: _emailController, keyboardType: TextInputType.emailAddress),

              const SizedBox(height: 24),
              const Text('Phone Number', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              CustomTextField(hintText: 'e.g. 0912 345 6789', controller: _phoneController, keyboardType: TextInputType.phone),

              const SizedBox(height: 24),
              const Text('Password', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              CustomTextField(hintText: 'Enter your password', controller: _passwordController, isPassword: true),

              const SizedBox(height: 24),
              const Text('Confirm Password', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              CustomTextField(hintText: 'Confirm your password', controller: _confirmPasswordController, isPassword: true),

              const SizedBox(height: 24),
              Text(isVendor ? 'Shop Name / Business Details' : 'Vehicle Model / Plate Number', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              CustomTextField(hintText: isVendor ? 'e.g. MotoParts Central' : 'e.g. Honda Click / ABC-1234', controller: _detailsController),

              const SizedBox(height: 32),
              const Text('Required Documents', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 16),

              _buildUploadCard(isVendor ? 'Business Permit' : "Driver's License", _doc1, () => _pickImage(1)),
              const SizedBox(height: 16),
              _buildUploadCard(isVendor ? 'Valid ID' : 'OR/CR', _doc2, () => _pickImage(2)),

              const SizedBox(height: 32),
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'I agree to the MotoFix Terms of Service and Privacy Policy',
                      style: TextStyle(fontSize: 13, color: Colors.blue[900], fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : CustomButton(
                      text: 'Submit Application', 
                      onPressed: _agreeToTerms ? _submitApplication : null,
                    ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUploadCard(String title, XFile? file, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: file != null ? Colors.green : const Color(0xFFD0E0FF), width: 2),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 5, offset: const Offset(0, 2))],
        ),
        child: Column(
          children: [
            if (file != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(file.path, height: 120, width: double.infinity, fit: BoxFit.cover),
              )
            else
              const Icon(Icons.cloud_upload_outlined, size: 40, color: Color(0xFF2E5BFF)),
            const SizedBox(height: 12),
            Text(file != null ? '$title Uploaded' : 'Upload $title', style: TextStyle(fontWeight: FontWeight.bold, color: file != null ? Colors.green : const Color(0xFF1A237E))),
            if (file == null) const Text('Tap to choose a photo', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
