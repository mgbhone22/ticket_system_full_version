import 'package:flutter/material.dart';

Widget buildClassChip(String busClass) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
        border: Border.all(color: Colors.amber.shade700),
        borderRadius: BorderRadius.circular(6)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star, color: Colors.amber.shade700, size: 14),
        const SizedBox(width: 4),
        Text(busClass,
            style: TextStyle(
                color: Colors.amber.shade800,
                fontWeight: FontWeight.bold,
                fontSize: 12)),
      ],
    ),
  );
}
