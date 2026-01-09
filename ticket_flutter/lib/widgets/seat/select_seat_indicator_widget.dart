// ⭐ MODIFIED: Removed Padding from this widget as its parent will handle spacing.
import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:flutter/material.dart';

Widget buildSelectedSeatsIndicator(dynamic widget, dynamic chosenSeats) {
  final List<int> chosenList = chosenSeats.toList();

  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      const Text(
        'Selected Seats:',
        style: TextStyle(
            fontSize: 15, color: Colors.black87, fontWeight: FontWeight.bold),
      ),
      const Spacer(),
      Row(
        children: List.generate(widget.numberOfSeats, (index) {
          final bool isSeatChosen = index < chosenList.length;
          final String seatText =
              isSeatChosen ? chosenList[index].toString() : '';

          return Container(
            width: 35,
            height: 35,
            margin: const EdgeInsets.only(left: 6.0),
            decoration: BoxDecoration(
              color:
                  isSeatChosen ? kPrimaryColor.withOpacity(0.9) : Colors.white,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: isSeatChosen ? kPrimaryColor : Colors.grey.shade400,
              ),
            ),
            child: Center(
              child: Text(
                seatText,
                style: TextStyle(
                  color: isSeatChosen ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          );
        }),
      ),
    ],
  );
}
