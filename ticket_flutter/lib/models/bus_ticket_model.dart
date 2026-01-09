// =========================================================================
// SECTION 2: MODEL CLASSES (UPDATED)
// =========================================================================

import 'package:ticket_flutter/api/api_constant.dart';

class TripDetails {
  final int id;
  final String busName;
  final String busNumber;
  final String startLocation;
  final String endLocation;
  final String startTime;
  final String endTime;
  final int price;
  final String classType;
  final int totalSeats;
  final String departureDate;
  final String imageUrl;
  final List<String> services;
  final String notice;

  TripDetails({
    required this.id,
    required this.busName,
    required this.busNumber,
    required this.startLocation,
    required this.endLocation,
    required this.startTime,
    required this.endTime,
    required this.price,
    required this.classType,
    required this.totalSeats,
    required this.departureDate,
    required this.imageUrl,
    required this.services,
    required this.notice,
  });

  // <-- ဒီ factory constructor ကို အသစ်ထည့်ပါ
  factory TripDetails.fromJson(Map<String, dynamic> json) {
    return TripDetails(
      id: json['id'],
      busName: json['bus_name'],
      busNumber: json['bus_number'],
      startLocation: json['start_location'],
      endLocation: json['end_location'],
      startTime: json['start_time'],
      endTime: json['end_time'],
      price: json['price'],
      classType: json['class_type'],
      totalSeats: json['total_seats'],
      departureDate: json['departure_date'],
      imageUrl: json['image_url'],
      services: List<String>.from(json['services']),
      notice: json['notice'],
    );
  }

  String get fullImageUrl =>
      imageUrl.startsWith('http') ? imageUrl : baseimageUrl + imageUrl;
}

class BusTicket {
  final TripDetails tripInfo;
  final int numberOfSeats;
  final Set<int> chosenSeats;
  final String userName;
  final String userPhoneNumber;
  final String chosenGender;
  final String chosenPassengerType;
  final String notes;
  final String status;

  const BusTicket({
    required this.tripInfo,
    required this.chosenSeats,
    required this.chosenGender,
    required this.chosenPassengerType,
    required this.userName,
    required this.numberOfSeats,
    required this.notes,
    required this.userPhoneNumber,
    this.status = "accepted",
  });

  // <-- ဒီ factory constructor ကို အသစ်ထည့်ပါ
  factory BusTicket.fromJson(Map<String, dynamic> json) {
    return BusTicket(
      tripInfo: TripDetails.fromJson(json['trip_info']),
      chosenSeats: Set<int>.from(json['chosen_seats']),
      chosenGender: json['chosen_gender'],
      chosenPassengerType: json['chosen_passenger_type'],
      userName: json['user_name'],
      numberOfSeats: json['number_of_seats'],
      notes: json['notes'],
      userPhoneNumber: json['user_phone_number'],
      status: json['status'],
    );
  }
}
