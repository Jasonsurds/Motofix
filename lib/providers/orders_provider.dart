import 'package:flutter/material.dart';

class OrdersProvider with ChangeNotifier {
  final List<dynamic> _orders = [];
  List<dynamic> get orders => [..._orders];
  // Note: This provider is being superseded by VendorOrdersProvider for live Firestore data.
}
