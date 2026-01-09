import 'package:flutter/material.dart';

class InfoColumn extends StatelessWidget {
  final String title;
  final Widget valueWidget;
  const InfoColumn({super.key, required this.title, required this.valueWidget});
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
      const SizedBox(height: 4),
      valueWidget,
    ]);
  }
}
