// lib/widgets/bus/trip_card_widget.dart (သို့မဟုတ် သက်ဆိုင်ရာ file)

import 'package:ticket_flutter/widgets/bus/info_column_widget.dart';
import 'package:flutter/material.dart';

Map<String, dynamic> getDayNightIconDetails(String time) {
  int hour = 0;
  try {
    // API ကလာတဲ့ 24-hour format "07:00:00" ကို တိုက်ရိုက်သုံးလို့ရတဲ့အတွက် ပိုရှင်းအောင်ပြင်ထား
    final timeParts = time.split(':');
    if (timeParts.isNotEmpty) {
      hour = int.parse(timeParts[0]);
    }
  } catch (e) {
    print("Error parsing time for icon: $time - $e");
  }

  if (hour >= 19 || hour < 6) {
    // ည ၇ နာရီ မှ မနက် ၆ နာရီ ကြား
    return {
      'icon': Icons.nights_stay_outlined,
      'color': Colors.indigo.shade300
    };
  }
  return {'icon': Icons.wb_sunny_outlined, 'color': Colors.orangeAccent};
}

Widget buildTopInfoBar(dynamic trip) {
  // trip object ရဲ့ type ကို dynamic သို့မဟုတ် TripInfo သတ်မှတ်ပါ
  final iconDetails = getDayNightIconDetails(trip.startTime);

  return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
    // --- ဒီနေရာကို ပြင်ဆင်ထားပါတယ် ---
    Image.network(
      trip.fullImageUrl, // <-- ဒီလိုပြောင်းပါ
      width: 80,
      height: 40,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        // ပုံ load လုပ်တာ မအောင်မြင်ရင် ဘာပြမလဲ
        return Icon(Icons.directions_bus, color: Colors.grey, size: 28);
      },
    ),
    // ---------------------------------
    const SizedBox(width: 12), // Spacing အနည်းငယ်ညှိထား
    Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InfoColumn(
            title: 'Departure On',
            valueWidget: Row(children: [
              Icon(iconDetails['icon'], color: iconDetails['color'], size: 16),
              const SizedBox(width: 5),
              Text(trip.startTime.substring(0, 5), // "07:00" 까지만แสดงရန်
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
              title: 'Seats', // "Seat" အစား "Seats" က ပိုအဆင်ပြေနိုင်
              valueWidget: Text(trip.seatsAvailable.toString(),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14))),
        ],
      ),
    )
  ]);
}
