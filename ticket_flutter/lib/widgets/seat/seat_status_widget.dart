import 'package:ticket_flutter/widgets/seat/detail_row_widget.dart';
import 'package:flutter/material.dart';

Widget buildSeatStatusRow(dynamic chosenSeats, dynamic widget) {
  final String label =
      chosenSeats.isEmpty ? 'Seats to select' : 'Selected Seats';
  final String value = chosenSeats.isEmpty
      ? '${widget.numberOfSeats} Seat${widget.numberOfSeats > 1 ? 's' : ''}'
      : '${chosenSeats.length} / ${widget.numberOfSeats}';

  return buildDetailRow(Icons.event_seat_outlined, label, value);
}
