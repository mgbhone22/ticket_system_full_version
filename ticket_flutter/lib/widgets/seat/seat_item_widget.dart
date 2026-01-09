// import 'package:flutter/material.dart';
// import 'package:bus_ticket_booking/constants/colors/color_constants.dart';

// // SeatState enum က SeatScreen ထဲမှာ ရှိပြီးသားဖြစ်ပေမယ့် ဒီဖိုင်ထဲမှာ ထပ်လိုအပ်ရင် သုံးဖို့
// enum SeatState { empty, chosen, filled, disabled }

// class Seat extends StatelessWidget {
//   final int seatNumber;
//   final SeatState state;
//   final double width;
//   final double horizontalMargin;
//   final Function(int)? onTap;

//   const Seat({
//     Key? key,
//     required this.seatNumber,
//     required this.state,
//     required this.width,
//     required this.horizontalMargin,
//     this.onTap,
//   }) : super(key: key);

//   Color _getBackgroundColor() {
//     switch (state) {
//       case SeatState.chosen:
//         return kPrimaryColor;
//       case SeatState.filled:
//         return Colors.grey.shade600;
//       case SeatState.disabled:
//         return Colors.grey.shade200;
//       case SeatState.empty:
//       default:
//         return Colors.white;
//     }
//   }

//   Color _getBorderColor() {
//     switch (state) {
//       case SeatState.chosen:
//       case SeatState.filled:
//         return kPrimaryColor;
//       case SeatState.disabled:
//         return Colors.grey.shade400;
//       case SeatState.empty:
//       default:
//         return Colors.grey.shade400;
//     }
//   }

//   Color _getTextColor() {
//     switch (state) {
//       case SeatState.chosen:
//         return Colors.white;
//       case SeatState.filled:
//       case SeatState.disabled:
//         return Colors.white;
//       case SeatState.empty:
//       default:
//         return Colors.black;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: width,
//       height: 45,
//       margin: EdgeInsets.symmetric(horizontal: horizontalMargin, vertical: 4),
//       child: InkWell(
//         onTap: state == SeatState.disabled || state == SeatState.filled
//             ? null
//             : () => onTap?.call(seatNumber),
//         child: Container(
//           alignment: Alignment.center,
//           decoration: BoxDecoration(
//             color: _getBackgroundColor(),
//             borderRadius: BorderRadius.circular(8),
//             border: Border.all(color: _getBorderColor(), width: 1.5),
//             boxShadow: [
//               if (state == SeatState.chosen)
//                 BoxShadow(
//                   color: kPrimaryColor.withOpacity(0.4),
//                   blurRadius: 8,
//                   offset: const Offset(0, 4),
//                 ),
//             ],
//           ),
//           child: Text(
//             seatNumber.toString(),
//             style: TextStyle(
//               color: _getTextColor(),
//               fontWeight: FontWeight.bold,
//               fontSize: 14,
//               decoration:
//                   state == SeatState.filled ? TextDecoration.lineThrough : null,
//               decorationColor: Colors.white,
//               decorationThickness: 2,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
