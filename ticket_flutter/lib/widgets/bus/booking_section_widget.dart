import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:ticket_flutter/models/bus_model.dart';
import 'package:ticket_flutter/screens/bus/bus_screen.dart';
import 'package:ticket_flutter/screens/seat/seat_screen.dart';
import 'package:flutter/material.dart';

class BookingSection extends StatelessWidget {
  final TripInfo trip;
  const BookingSection({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: () {
            // BusScreen ၏ state မှ user ရွေးချယ်ထားသော အချက်အလက်များကို ရယူပါ
            final busScreenState =
                context.findAncestorStateOfType<FlightScreenState>();

            // busScreenState မရှိပါက (အမှားအယွင်းမဖြစ်အောင်) ဆက်မလုပ်ဆောင်ပါ
            if (busScreenState == null) {
              // Optional: Show a snackbar or log an error
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text("Could not process request. Please try again."),
              ));
              return;
            }

            // ⭐⭐⭐ MAJOR CHANGE HERE ⭐⭐⭐
            // SeatScreen သို့သွားသောအခါ ပြင်ဆင်ထားသည့်ပုံစံအသစ်ဖြင့် data ပေးပို့ပါ
            Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => SeatScreen(
                // 1. trip object တစ်ခုလုံးကို ပေးလိုက်ပါ
                tripInfo: trip,
                // 2. BusScreen မှ ရွေးထားသော ခုံအရေအတွက်ကို ပေးလိုက်ပါ
                numberOfSeats: busScreenState.numberOfSeats,
              ),
            ));
          },
          style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 26, vertical: 10)),
          child: const Text('Select'),
        )
      ],
    );
  }
}

// ⭐ This widget is already well-written and needs no changes. ⭐
class ClassTypeChip extends StatelessWidget {
  final String classType;
  const ClassTypeChip({super.key, required this.classType});

  @override
  Widget build(BuildContext context) {
    Color chipColor;
    Color textColor;
    switch (classType.toLowerCase()) {
      case 'vip':
        chipColor = Colors.orange.shade100;
        textColor = Colors.orange.shade800;
        break;
      case 'standard':
        chipColor = Colors.green.shade100;
        textColor = Colors.green.shade800;
        break;
      default:
        chipColor = Colors.blue.shade100;
        textColor = Colors.blue.shade800;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
          color: chipColor, borderRadius: BorderRadius.circular(6)),
      child: Text(classType,
          style: TextStyle(
              color: textColor, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }
}
