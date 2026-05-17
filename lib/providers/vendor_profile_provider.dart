import 'package:flutter/material.dart';

class VendorProfileProvider with ChangeNotifier {
  String shopName = 'Loading...';
  String email = '';
  String status = '';
  int productsCount = 0;
  int totalOrders = 0;
  double revenue = 0.0;

  // This should be updated via Firestore sync in the future
  void updateProfile({
    String? shopName,
    String? email,
    String? status,
    int? productsCount,
    int? totalOrders,
    double? revenue,
  }) {
    if (shopName != null) this.shopName = shopName;
    if (email != null) this.email = email;
    if (status != null) this.status = status;
    if (productsCount != null) this.productsCount = productsCount;
    if (totalOrders != null) this.totalOrders = totalOrders;
    if (revenue != null) this.revenue = revenue;
    notifyListeners();
  }
}
