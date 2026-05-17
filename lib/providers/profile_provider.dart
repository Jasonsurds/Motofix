import 'package:flutter/material.dart';

class ProfileProvider with ChangeNotifier {
  final String name = 'Juan Dela Cruz';
  final String email = 'juan.delacruz@email.com';
  final String membershipType = 'Premium Member';
  final int ordersCount = 24;
  final int favoritesCount = 12;
  final double totalSpent = 12450.0;

  // Add more profile logic as needed
}
