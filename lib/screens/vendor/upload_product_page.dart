import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../services/auth_service.dart';

class UploadProductPage extends StatefulWidget {
  final Product? product;
  const UploadProductPage({super.key, this.product});

  @override
  State<UploadProductPage> createState() => _UploadProductPageState();
}

class _UploadProductPageState extends State<UploadProductPage> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedCategory;
  XFile? _imageFile;
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();
  final cloudinary = CloudinaryPublic('dwsodgp5x', 'ztew2uek', cache: false);

  final List<String> _categories = [
    'Engine Parts',
    'Brakes',
    'Suspension',
    'Electrical',
    'Body Parts',
    'Tires & Wheels',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _priceController.text = widget.product!.price.toString();
      _stockController.text = widget.product!.stock.toString();
      _descriptionController.text = widget.product!.description;
      _selectedCategory = widget.product!.category;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (image != null) {
      setState(() {
        _imageFile = image;
      });
    }
  }

  Future<String?> _uploadImage(XFile file) async {
    try {
      CloudinaryResponse response;
      if (kIsWeb) {
        response = await cloudinary.uploadFile(
          CloudinaryFile.fromBytesData(
            await file.readAsBytes(),
            identifier: file.name,
            folder: 'motofix/products',
            resourceType: CloudinaryResourceType.Image,
          ),
        );
      } else {
        response = await cloudinary.uploadFile(
          CloudinaryFile.fromFile(
            file.path,
            folder: 'motofix/products',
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

  Future<void> _handleUpload() async {
    if ((_imageFile == null && widget.product == null) ||
        _nameController.text.isEmpty ||
        _priceController.text.isEmpty ||
        _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields and pick an image'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String imageUrl = widget.product?.imagePath ?? '';

      if (_imageFile != null) {
        final uploadedUrl = await _uploadImage(_imageFile!);
        if (uploadedUrl == null) throw Exception('Failed to upload image');
        imageUrl = uploadedUrl;
      }

      final product = Product(
        id: widget.product?.id ?? const Uuid().v4(),
        name: _nameController.text.trim(),
        category: _selectedCategory!,
        price: double.parse(_priceController.text),
        stock: int.parse(
          _stockController.text.isEmpty ? '0' : _stockController.text,
        ),
        imagePath: imageUrl,
        description: _descriptionController.text.trim(),
        vendorId:
            widget.product?.vendorId ?? AuthService().currentUser?.uid ?? '',
        createdAt: widget.product?.createdAt,
      );

      if (!mounted) return;

      final success = await Provider.of<ProductProvider>(
        context,
        listen: false,
      ).uploadProduct(product);

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product uploaded successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        throw Exception('Failed to save product to database');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E5BFF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.product == null ? 'Upload New Product' : 'Edit Product',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('Product Image'),
                  const SizedBox(height: 12),
                  _buildImageUploadPlaceholder(),
                  const SizedBox(height: 24),
                  _buildLabel('Product Name'),
                  const SizedBox(height: 12),
                  _buildTextField(_nameController, 'e.g., Brake Pads Set'),
                  const SizedBox(height: 24),
                  _buildLabel('Category'),
                  const SizedBox(height: 12),
                  _buildDropdownField('Select category'),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('Price (₱)'),
                            const SizedBox(height: 12),
                            _buildTextField(
                              _priceController,
                              '0',
                              keyboardType: TextInputType.number,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('Stock'),
                            const SizedBox(height: 12),
                            _buildTextField(
                              _stockController,
                              '0',
                              keyboardType: TextInputType.number,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildLabel('Description'),
                  const SizedBox(height: 12),
                  _buildTextField(
                    _descriptionController,
                    'Product description...',
                    maxLines: 4,
                  ),
                  const SizedBox(height: 40),
                  Row(
                    children: [
                      Expanded(
                        child: _buildButton(
                          'Cancel',
                          onPressed: () => Navigator.pop(context),
                          isSecondary: true,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildButton(
                          widget.product == null
                              ? 'Upload Product'
                              : 'Update Product',
                          onPressed: _handleUpload,
                          icon: widget.product == null
                              ? Icons.upload_rounded
                              : Icons.save_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1A237E),
      ),
    );
  }

  Widget _buildImageUploadPlaceholder() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: double.infinity,
        height: 180,
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFF),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _imageFile != null ? Colors.green : const Color(0xFFE8EFFF),
            width: 2,
          ),
        ),
        child: _imageFile != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: kIsWeb
                    ? Image.network(
                        _imageFile!.path,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      )
                    : Image.file(
                        File(_imageFile!.path),
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
              )
            : widget.product != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.network(
                  widget.product!.imagePath,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.image_outlined,
                    size: 48,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Click to upload image',
                    style: TextStyle(
                      color: Color(0xFF1A237E),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'PNG, JPG up to 5MB',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint, {
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.black),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.blueGrey, fontSize: 14),
        filled: true,
        fillColor: const Color(0xFFF8FAFF),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE8EFFF)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE8EFFF)),
        ),
      ),
    );
  }

  Widget _buildDropdownField(String hint) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EFFF)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          hint: Text(
            hint,
            style: const TextStyle(color: Colors.blueGrey, fontSize: 14),
          ),
          isExpanded: true,
          value: _selectedCategory,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
          ), // Selected value color
          dropdownColor: Colors.white,
          items: _categories.map((String category) {
            return DropdownMenuItem<String>(
              value: category,
              child: Text(
                category,
                style: const TextStyle(color: Colors.black), // Menu item color
              ),
            );
          }).toList(),
          onChanged: (val) {
            setState(() {
              _selectedCategory = val;
            });
          },
        ),
      ),
    );
  }

  Widget _buildButton(
    String label, {
    required VoidCallback onPressed,
    bool isSecondary = false,
    IconData? icon,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isSecondary
            ? const Color(0xFFF5F5F5)
            : const Color(0xFF2E5BFF),
        foregroundColor: isSecondary ? Colors.black87 : Colors.white,
        minimumSize: const Size(double.infinity, 56),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
