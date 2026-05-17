import 'package:flutter/material.dart';

class InfoItem extends StatelessWidget {
  final String title;
  final String subTitle;
  final Color color;

  const InfoItem({
    super.key,
    required this.title,
    required this.subTitle,
    this.color = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subTitle,
          style: const TextStyle(
            color: Color(0xFF1A1D2D),
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
