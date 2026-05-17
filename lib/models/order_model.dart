import 'package:flutter/material.dart';

enum OrderStatus { delivering, completed, processing }

class OrderModel {
  final String id;
  final String date;
  final OrderStatus status;
  final int itemsCount;
  final double totalAmount;
  final String statusText;
  final IconData statusIcon;

  OrderModel({
    required this.id,
    required this.date,
    required this.status,
    required this.itemsCount,
    required this.totalAmount,
    required this.statusText,
    required this.statusIcon,
  });
}
