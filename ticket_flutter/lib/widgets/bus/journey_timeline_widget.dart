import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// ဤနေရာတွင် သင်၏ color constants file ကို import လုပ်ရန် လိုအပ်ပါသည်။
// ဥပမာ: import 'package:ticket_flutter/constants/colors/color_constants.dart';

class JourneyTimeline extends StatelessWidget {
  final String startTime, startLocation, endTime, endLocation;
  const JourneyTimeline(
      {super.key,
      required this.startTime,
      required this.startLocation,
      required this.endTime,
      required this.endLocation});

  @override
  Widget build(BuildContext context) {
    final DateTime parsedStartTime = DateFormat("HH:mm:ss").parse(startTime);
    final String formattedStartTime =
        DateFormat("h:mm a").format(parsedStartTime);

    final DateTime parsedEndTime = DateFormat("HH:mm:ss").parse(endTime);
    final String formattedEndTime = DateFormat("h:mm a").format(parsedEndTime);
    return Row(
      children: [
        // အစပိုင်း Section (နေရာ ၄၀% ယူထားသည်)
        Flexible(
          flex: 4,
          child: Row(
            children: [
              const Icon(Icons.trip_origin, color: kPrimaryColor, size: 14),
              const SizedBox(width: 8),
              // စာသားရှည်လျှင် အလိုအလျောက် ... ဖြစ်သွားစေရန် Flexible ထပ်သုံးထားသည်
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      startLocation,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15),
                      overflow:
                          TextOverflow.ellipsis, // စာသားရှည်လျှင် ... ပြပေးမည်
                    ),
                    Text(
                      formattedStartTime,
                      style:
                          TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // မျဉ်းကြောင်း Section (နေရာ ၂၀% ယူထားသည်)
        Flexible(
          flex: 3,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            height: 1.5,
            color: kPrimaryColor,
          ),
        ),

        // အဆုံးပိုင်း Section (နေရာ ၄၀% ယူထားသည်)
        Flexible(
          flex: 4,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end, // ညာဘက်သို့ကပ်ထားသည်
            children: [
              // စာသားရှည်လျှင် အလိုအလျောက် ... ဖြစ်သွားစေရန် Flexible ထပ်သုံးထားသည်
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      endLocation,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15),
                      overflow:
                          TextOverflow.ellipsis, // စာသားရှည်လျှင် ... ပြပေးမည်
                      textAlign: TextAlign.end,
                    ),
                    Text(
                      formattedEndTime,
                      style:
                          TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.circle, color: kPrimaryColor, size: 14),
            ],
          ),
        ),
      ],
    );
  }
}
