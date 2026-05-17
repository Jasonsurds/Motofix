import '../models/product_model.dart';

class ProductData {
  static const List<Product> allProducts = [];

  static List<Product> getProductsByCategory(String category) {
    return allProducts.where((p) => p.category == category).toList();
  }
}
