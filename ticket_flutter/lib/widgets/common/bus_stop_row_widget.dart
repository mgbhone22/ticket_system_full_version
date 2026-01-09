import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:flutter/material.dart';

Widget buildStopsRow({required List<String> stops}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.alt_route_outlined, color: Colors.grey.shade500, size: 20),
        const SizedBox(width: 16),
        Text("Stops",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
        const SizedBox(width: 10),
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 6.0,
            runSpacing: 6.0,
            children: stops
                .map((stop) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8.0, vertical: 4.0),
                      decoration: BoxDecoration(
                        color: kPrimaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Text(
                        stop,
                        style: const TextStyle(
                          color: kPrimaryColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ))
                .toList(),
          ),
        )
      ],
    ),
  );
}
