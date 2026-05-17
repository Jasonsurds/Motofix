import 'package:flutter/material.dart';

class RiderHistoryItem {
  final String id;
  final String customerName;
  final String address;
  final String date;
  final String time;
  final String status;
  final int itemsCount;
  final double earnings;

  RiderHistoryItem({
    required this.id,
    required this.customerName,
    required this.address,
    required this.date,
    required this.time,
    required this.status,
    required this.itemsCount,
    required this.earnings,
  });
}

class RiderHistoryProvider with ChangeNotifier {
  final List<RiderHistoryItem> _history = [];

  List<RiderHistoryItem> get history => [..._history];

  Map<String, List<RiderHistoryItem>> get groupedHistory {
    final Map<String, List<RiderHistoryItem>> groups = {};
    for (var item in _history) {
      if (!groups.containsKey(item.date)) {
        groups[item.date] = [];
      }
      groups[item.date]!.add(item);
    }
    return groups;
  }

  int get totalDeliveries => _history.length;
  double get totalEarnings => _history.fold(0, (sum, item) => sum + item.earnings);
}
