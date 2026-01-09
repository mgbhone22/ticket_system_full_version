import 'package:ticket_flutter/widgets/bus/build_main_content_widget.dart';
import 'package:flutter/material.dart';

Widget buildInfoRow(IconData icon, String label, String value,
    {bool isNote = false}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: Row(
      crossAxisAlignment:
          isNote ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Icon(icon, color: kPrimaryColor, size: 20),
        const SizedBox(width: 16),
        Text(label, style: TextStyle(color: Colors.black, fontSize: 14)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              fontStyle: isNote ? FontStyle.italic : FontStyle.normal,
            ),
          ),
        ),
      ],
    ),
  );
}
