import 'package:flutter/material.dart';

Widget buildNoticeRow(
    {required IconData icon, required Color color, required String text}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: color, size: 20),
      const SizedBox(width: 16),
      Expanded(
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: Colors.red,
          ),
        ),
      ),
    ],
  );
}
