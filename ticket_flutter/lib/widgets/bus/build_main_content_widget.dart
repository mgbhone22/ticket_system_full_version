import 'package:flutter/material.dart';
import 'package:ticket_flutter/widgets/bus/journey_timeline_widget.dart';
import 'package:ticket_flutter/widgets/bus/booking_section_widget.dart';

// ဥပမာအနေဖြင့် kPrimaryColor ကို ဤနေရာတွင် သတ်မှတ်ထားသည်
const kPrimaryColor = Color(0xFF3F51B5);

// ClassTypeChip widget ကို ဤနေရာတွင် import လုပ်ရန် (သို့) define လုပ်ရန် လိုအပ်ပါသည်။
// ဥပမာအနေဖြင့် အောက်တွင် Placeholder widget များ ဖန်တီးထားပါသည်။
class ClassTypeChip extends StatelessWidget {
  final String classType;
  const ClassTypeChip({Key? key, required this.classType}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(classType),
      labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      backgroundColor: Colors.blue.shade50,
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.blue.shade200),
      ),
    );
  }
}

Widget buildMainContent(dynamic trip) {
  // 'trip' object အတွက် တိကျသော Type ကို သတ်မှတ်ပေးသင့်ပါသည်။
  return Column(
    // Column ၏ ကလေးများကို ဘယ်ဘက်သို့ ကပ်ထားရန်
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // ပထမတန်း: Journey Timeline
      JourneyTimeline(
          startTime: trip.startTime,
          startLocation: trip.startLocation,
          endTime: trip.endTime,
          endLocation: trip.endLocation),

      // ပထမတန်းနှင့် ဒုတိယတန်းကြား အကွာအဝေး
      const SizedBox(height: 10),
      const Divider(height: 1, color: Color(0xFFF0F4F8)),

      // ဒုတိယတန်း: Chip, Price နှင့် Button
      Row(
        // ကလေးများကို ညီတူညီမျှ နေရာခွဲဝေပေးပြီး၊ ဒေါင်လိုက် အလယ်တည့်တည့် ချိန်ညှိရန်
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ဘယ်ဘက်ခြမ်း: Class Type Chip
          ClassTypeChip(classType: trip.classType),

          // အလယ်: Price Text
          Text('${trip.price} KS',
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: kPrimaryColor)),

          // ညာဘက်ခြမ်း: Booking Section (Button)
          // BookingSection widget သည် ခလုတ်ကို ပြသရန် တာဝန်ယူသည်။
          BookingSection(trip: trip),
        ],
      ),
    ],
  );
}
