import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:motofix/widgets/home/info_item.dart';
import 'package:motofix/widgets/home/category_card.dart';
import 'package:motofix/widgets/shared/notification_badge.dart';
import 'package:motofix/screens/customer/category_detail_page.dart';
import 'package:motofix/providers/profile_provider.dart';
import 'package:motofix/models/product_model.dart';
import 'package:motofix/services/auth_service.dart';
import 'package:motofix/providers/product_provider.dart';
import 'package:motofix/providers/cart_provider.dart';

class CustomerHomePage extends StatefulWidget {
  const CustomerHomePage({super.key});

  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false).fetchProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context),
            if (_searchQuery.isEmpty) ...[
              const SizedBox(height: 20),
              _buildInfoCard(),
              const SizedBox(height: 32),
              _buildCategoriesSection(context),
            ] else ...[
              const SizedBox(height: 24),
              _buildSearchResultsSection(context),
            ],
            const SizedBox(height: 100), // Spacing for bottom nav
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider>(context);
    final user = AuthService().currentUser;
    final fullName = user?.displayName?.isNotEmpty == true 
        ? user!.displayName! 
        : profileProvider.name;
    final firstName = fullName.split(' ').first;

    return Container(
      padding: const EdgeInsets.only(top: 60, left: 24, right: 24, bottom: 32),
      decoration: const BoxDecoration(
        color: Color(0xFF2E5BFF),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'MotoFix',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const NotificationBadge(),
            ],
          ),
          const SizedBox(height: 24),
          // Search Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search motor parts...',
                hintStyle: const TextStyle(color: Colors.grey),
                border: InputBorder.none,
                icon: const Icon(Icons.search, color: Colors.grey),
                suffixIcon: _searchQuery.isNotEmpty 
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Welcome Back, $firstName!',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Find quality parts for your ride',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const InfoItem(title: 'Quick Delivery', subTitle: '2-3 Hours'),
          _buildDivider(),
          const InfoItem(title: 'Free Shipping', subTitle: 'Over ₱500'),
          _buildDivider(),
          const InfoItem(title: 'Support', subTitle: '24/7'),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(height: 30, width: 1, color: Colors.grey[200]);
  }

  Widget _buildCategoriesSection(BuildContext context) {
    return StreamBuilder<List<Product>>(
      stream: Provider.of<ProductProvider>(context, listen: false).getAllProductsStream(),
      builder: (context, snapshot) {
        final products = snapshot.data ?? [];

        int getCategoryCount(String categoryName) {
          return products.where((p) => p.category == categoryName).length;
        }

        final allCategories = [
          CategoryCard(
            name: 'Engine Parts',
            count: '${getCategoryCount('Engine Parts')} items',
            imagePath: 'assets/images/engine.jpg',
            onTap: () => _navigateToCategory(context, 'Engine Parts', 'assets/images/engine.jpg'),
          ),
      CategoryCard(
        name: 'Brakes',
        count: '${getCategoryCount('Brakes')} items',
        imagePath: 'assets/images/brakes.jpg',
        onTap: () => _navigateToCategory(context, 'Brakes', 'assets/images/brakes.jpg'),
      ),
      CategoryCard(
        name: 'Suspension',
        count: '${getCategoryCount('Suspension')} items',
        imagePath: 'assets/images/suspension.png',
        onTap: () => _navigateToCategory(context, 'Suspension', 'assets/images/suspension.png'),
      ),
      CategoryCard(
        name: 'Electrical',
        count: '${getCategoryCount('Electrical')} items',
        imagePath: 'assets/images/electrical.jpg',
        onTap: () => _navigateToCategory(context, 'Electrical', 'assets/images/electrical.jpg'),
      ),
      CategoryCard(
        name: 'Body Parts',
        count: '${getCategoryCount('Body Parts')} items',
        imagePath: 'assets/images/body_parts.jpg',
        onTap: () => _navigateToCategory(context, 'Body Parts', 'assets/images/body_parts.jpg'),
      ),
      CategoryCard(
        name: 'Tires & Wheels',
        count: '${getCategoryCount('Tires & Wheels')} items',
        imagePath: 'assets/images/tires_and_wheels.jpg',
        onTap: () => _navigateToCategory(context, 'Tires & Wheels', 'assets/images/tires_and_wheels.jpg'),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Categories',
                style: TextStyle(
                  color: Color(0xFF1A1D2D),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
              const SizedBox(height: 16),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.4,
                children: allCategories,
              ),
            ],
          ),
        );
      },
    );
  }

  void _navigateToCategory(BuildContext context, String name, String image) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryDetailPage(categoryName: name, imagePath: image),
      ),
    );
  }

  Widget _buildSearchResultsSection(BuildContext context) {
    return StreamBuilder<List<Product>>(
      stream: Provider.of<ProductProvider>(context, listen: false).getAllProductsStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final products = snapshot.data ?? [];
        final query = _searchQuery.toLowerCase();
        final searchResults = products.where((p) {
          final name = (p.name as dynamic) ?? '';
          final category = (p.category as dynamic) ?? '';
          final desc = (p.description as dynamic) ?? '';
          return name.toString().toLowerCase().contains(query) || 
                 category.toString().toLowerCase().contains(query) ||
                 desc.toString().toLowerCase().contains(query);
        }).toList();

        if (searchResults.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: Text(
                'No products match your search.',
                style: TextStyle(color: Colors.blueGrey, fontSize: 16),
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Search Results (${searchResults.length})',
                style: const TextStyle(
                  color: Color(0xFF1A1D2D),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.7,
                ),
                itemCount: searchResults.length,
                itemBuilder: (context, index) {
                  return _buildProductCard(context, searchResults[index]);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Container(
                color: Colors.grey[100],
                width: double.infinity,
                child: product.imagePath.startsWith('http')
                    ? Image.network(
                        product.imagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.broken_image, color: Colors.grey),
                      )
                    : Image.asset(
                        product.imagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.broken_image, color: Colors.grey),
                      ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (((product.description as dynamic) ?? '').toString().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    product.description,
                    style: const TextStyle(
                      color: Colors.blueGrey,
                      fontSize: 11,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  '₱${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Color(0xFF2E5BFF),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Provider.of<CartProvider>(context, listen: false).addItem(product);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${product.name} added to cart'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E5BFF),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text('Add to Cart', style: TextStyle(fontSize: 11)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
