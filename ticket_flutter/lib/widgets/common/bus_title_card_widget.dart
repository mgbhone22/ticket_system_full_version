import 'package:flutter/material.dart';

Widget buildTitledCard(
    {required String title, required List<Widget> children}) {
  return Container(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
    decoration: BoxDecoration(
      color: const Color.fromARGB(13, 3, 3, 85),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.grey.shade200),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87)),
        const Divider(height: 24, thickness: 0.5),
        ...children,
      ],
    ),
  );
}
