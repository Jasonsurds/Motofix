import 'package:flutter/material.dart';

class OrderCard extends StatelessWidget {
  final String orderId;
  final String customerName;
  final String itemsCount;
  final String totalPrice;
  final String status;
  final Color statusColor;

  const OrderCard({
    super.key,
    required this.orderId,
    required this.customerName,
    required this.itemsCount,
    required this.totalPrice,
    required this.status,
    this.statusColor = const Color(0xFF2E5BFF),
  });

  @override
  Widget build(BuildContext context) {
    final statusBgColor = statusColor.withAlpha(20);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withAlpha(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                orderId,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A237E),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              customerName,
              style: const TextStyle(
                color: Color(0xFF2E5BFF),
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                itemsCount,
                style: const TextStyle(
                  color: Color(0xFF2E5BFF),
                  fontSize: 13,
                ),
              ),
              Text(
                totalPrice,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E5BFF),
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
