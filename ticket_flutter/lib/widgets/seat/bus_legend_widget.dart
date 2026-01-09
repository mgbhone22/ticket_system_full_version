import 'package:ticket_flutter/screens/seat/seat_selection_screen.dart';
import 'package:ticket_flutter/widgets/seat/bus_legend_item_widget.dart';
import 'package:flutter/material.dart';

Widget buildLegend() {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      buildLegendItem(getColorForState(SeatState.empty), 'Empty'),
      buildLegendItem(getColorForState(SeatState.chosen), 'Chosen'),
      buildLegendItem(getColorForState(SeatState.filled), 'Filled'),
      buildLegendItem(getColorForState(SeatState.disabled), 'Unavailable'),
    ],
  );
}
