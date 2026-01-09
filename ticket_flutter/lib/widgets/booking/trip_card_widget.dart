import 'package:ticket_flutter/models/bus_model.dart';
import 'package:ticket_flutter/widgets/bus/build_main_content_widget.dart';
import 'package:ticket_flutter/widgets/bus/bus_Top_Info_Bar_widget.dart';
import 'package:flutter/material.dart';

class TripCard extends StatelessWidget {
  final TripInfo trip;
  const TripCard({super.key, required this.trip});
  Map<String, dynamic> getDayNightIconDetails(String time) {
    int hour = 0;
    try {
      final timePart = time.split(' ')[0];
      hour = int.parse(timePart.split(':')[0]);
      if (time.toLowerCase().contains('pm') && hour != 12) hour += 12;
      if (time.toLowerCase().contains('am') && hour == 12) hour = 0;
    } catch (e) {
      print("Error parsing time for icon: $time - $e");
    }
    if (hour >= 19 || hour < 6) {
      return {
        'icon': Icons.nights_stay_outlined,
        'color': Colors.indigo.shade300
      };
    }
    return {'icon': Icons.wb_sunny_outlined, 'color': Colors.orangeAccent};
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: const [
          BoxShadow(
              color: Color.fromARGB(51, 158, 158, 158),
              blurRadius: 10,
              spreadRadius: 1,
              offset: Offset(0, 4))
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          children: [
            buildTopInfoBar(trip),
            const SizedBox(height: 10.0),
            const Divider(height: 1, color: Color(0xFFF0F4F8)),
            const SizedBox(height: 10.0),
            buildMainContent(trip),
          ],
        ),
      ),
    );
  }
}
