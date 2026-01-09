import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:flutter/material.dart';

class SeatScreen extends StatelessWidget {
  final String fromCity;
  final String toCity;
  final DateTime departureDate;
  final String busClass;
  final int numberOfSeats;
  final String image;
  final int price;
  final String busName;
  final String busNumber;
  final String startTime;
  final String endTime;
  final List<String> services;

  const SeatScreen({
    super.key,
    required this.fromCity,
    required this.toCity,
    required this.departureDate,
    required this.busClass,
    required this.numberOfSeats,
    required this.image,
    required this.price,
    required this.busName,
    required this.busNumber,
    required this.startTime,
    required this.endTime,
    required this.services,
  });

  @override
  Widget build(BuildContext context) {
    return SeatScreen(
      fromCity: fromCity,
      toCity: toCity,
      departureDate: departureDate,
      busClass: busClass,
      numberOfSeats: numberOfSeats,
      image: image,
      price: price,
      busName: busName,
      busNumber: busNumber,
      startTime: startTime,
      endTime: endTime,
      services: services,
    );
  }
}

enum SeatState { empty, chosen, filled, disabled }

enum LayoutItemType { seat, lockedSeat, emptySpace, driver, label }

class SeatLayoutItem {
  final int id;
  final LayoutItemType type;
  SeatLayoutItem(this.id, this.type);
}

Color getColorForState(SeatState state) {
  switch (state) {
    case SeatState.empty:
      return Colors.white;
    case SeatState.chosen:
      return kPrimaryColor;
    case SeatState.filled:
      return Colors.grey.shade600;
    case SeatState.disabled:
      return Colors.grey.shade300;
  }
}

class Seat extends StatelessWidget {
  final int seatNumber;
  final SeatState state;
  final Function(int)? onTap;
  final double width;
  final double horizontalMargin;

  const Seat({
    super.key,
    required this.seatNumber,
    required this.state,
    this.onTap,
    required this.width,
    required this.horizontalMargin,
  });

  @override
  Widget build(BuildContext context) {
    final bool isTappable =
        state != SeatState.disabled && state != SeatState.filled;

    return GestureDetector(
      onTap: isTappable ? () => onTap!(seatNumber) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin:
            EdgeInsets.symmetric(horizontal: horizontalMargin, vertical: 5.0),
        width: width,
        height: 55,
        transform: state == SeatState.chosen
            ? (Matrix4.identity()..scale(1.1))
            : Matrix4.identity(),
        transformAlignment: Alignment.center,
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: getColorForState(state),
          borderRadius: BorderRadius.circular(5),
          border: (state == SeatState.empty || state == SeatState.disabled)
              ? Border.all(color: Colors.grey.shade400, width: 1)
              : null,
          boxShadow: state == SeatState.chosen
              ? [
                  BoxShadow(
                    color: kPrimaryColor.withOpacity(0.5),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Center(
          child: state == SeatState.filled
              ? const Icon(Icons.lock, color: Colors.white, size: 24)
              : Text(
                  seatNumber.toString(),
                  style: TextStyle(
                    color: state == SeatState.chosen
                        ? Colors.white
                        : state == SeatState.disabled
                            ? Colors.grey.shade500
                            : Colors.black54,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
        ),
      ),
    );
  }
}
