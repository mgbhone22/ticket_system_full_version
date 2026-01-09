import 'package:ticket_flutter/widgets/bus/info_column_widget.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // <-- ဒီ line လိုအပ်ပါတယ်

Map<String, dynamic> getDayNightIconDetails(String time) {
  int hour = 0;
  try {
    final timeParts = time.split(':');
    if (timeParts.isNotEmpty) {
      hour = int.parse(timeParts[0]);
    }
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

// 24-hour time string ("21:00:00") ကို "9:00 PM" 12-hour format ပြောင်းဖို့
String formatTimeTo12Hour(String time24) {
  try {
    final dateTime = DateFormat("HH:mm:ss").parse(time24);
    return DateFormat("h:mm a").format(dateTime); // "9:00 PM"
  } catch (e) {
    print("Error formatting time: $time24 - $e");
    return time24; // fallback
  }
}

Widget buildTopInfoBar(dynamic trip) {
  final iconDetails = getDayNightIconDetails(trip.startTime);
  final formattedTime = formatTimeTo12Hour(trip.startTime);

  return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
    Image.network(
      trip.fullImageUrl,
      width: 80,
      height: 40,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Icon(Icons.directions_bus, color: Colors.grey, size: 28);
      },
    ),
    const SizedBox(width: 12),
    Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InfoColumn(
            title: 'Departure On',
            valueWidget: Row(children: [
              Icon(iconDetails['icon'], color: iconDetails['color'], size: 16),
              const SizedBox(width: 5),
              Text(formattedTime, // <-- AM/PM format ပြောင်းပြီးအသုံးပြု
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14))
            ]),
          ),
          InfoColumn(
              title: 'Travel Time',
              valueWidget: Text(trip.travelTime,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14))),
          InfoColumn(
              title: 'Seats',
              valueWidget: Text(trip.seatsAvailable.toString(),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14))),
        ],
      ),
    )
  ]);
}
