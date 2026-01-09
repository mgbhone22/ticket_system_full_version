import 'package:flutter/material.dart';

Widget buildServiceChip(String serviceName) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.check_circle, color: Colors.green.shade600, size: 16),
      const SizedBox(width: 6),
      Text(serviceName,
          style: TextStyle(fontSize: 14, color: Colors.grey.shade800)),
    ],
  );
}
