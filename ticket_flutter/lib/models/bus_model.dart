// lib/models/bus_model.dart

import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:ticket_flutter/api/api_constant.dart'; // Make sure you have this file

class TripInfo {
  final String id;
  final String startLocation;
  final String endLocation;
  final String departureDate;
  final String arrivalDate;
  final String startTime;
  final String endTime;
  final String classType;
  final int price;
  final int seatsAvailable;
  final String busName;
  final String busNumber;
  final String operatorLogo;
  final String image;
  final List<String> services;
  final String notice;
  final List<int> bookedSeats;

  TripInfo({
    required this.id,
    required this.startLocation,
    required this.endLocation,
    required this.departureDate,
    required this.arrivalDate,
    required this.startTime,
    required this.endTime,
    required this.classType,
    required this.price,
    required this.seatsAvailable,
    required this.busName,
    required this.busNumber,
    required this.operatorLogo,
    required this.image,
    required this.services,
    required this.notice,
    required this.bookedSeats,
  });

  factory TripInfo.fromJson(Map<String, dynamic> json) {
    List<String> servicesList = [];
    if (json['flight_service'] != null && json['flight_service'] is String) {
      try {
        final decodedServices = jsonDecode(json['flight_service']);
        if (decodedServices is List) {
          servicesList =
              decodedServices.map((service) => service.toString()).toList();
        }
      } catch (e) {
        // Handle error
      }
    }

    int parsedPrice =
        double.tryParse(json['fare_per_seat']?.toString() ?? '0')?.toInt() ?? 0;

    // A list to hold the booked seat numbers as integers
    final List<int> bookedSeatsList = [];
    final dynamic bookedSeatsJson = json['booked_seats'];
    if (bookedSeatsJson != null && bookedSeatsJson is List) {
      for (final seat in bookedSeatsJson) {
        if (seat is Map<String, dynamic> && seat['seat_number'] != null) {
          final seatNumber = int.tryParse(seat['seat_number'].toString());
          if (seatNumber != null) {
            bookedSeatsList.add(seatNumber);
          }
        }
      }
    }

    return TripInfo(
      id: json['way_schedule_id']?.toString() ?? '',
      startLocation: json['from_city_name'] ?? '',
      endLocation: json['to_city_name'] ?? '',
      departureDate: json['departure_date'] ?? '',
      arrivalDate: json['arrival_date'] ?? '',
      startTime: json['departure_time'] ?? '',
      endTime: json['arrival_time'] ?? '',
      classType: json['flight_type'] ?? 'Standard',
      price: parsedPrice,
      seatsAvailable: json['seats_available'] ?? 25,
      busName: json['airline_name'] ?? 'Unknown flight',
      busNumber: json['flight_number'] ?? '',
      operatorLogo: json['operator_logo'] ?? '',
      image: json['flight_image'] ?? '',
      services: servicesList,
      notice: json['flight_notice'] ?? '',
      bookedSeats: bookedSeatsList,
    );
  }

  String get travelTime {
    try {
      final format = DateFormat('yyyy-MM-dd HH:mm:ss');

      final cleanedStartTime = startTime.trim();
      final cleanedEndTime = endTime.trim();
      final cleanedDepartureDate = departureDate.trim();
      final cleanedArrivalDate = arrivalDate.trim();

      print('[DEBUG] departureDate: "$cleanedDepartureDate"');
      print('[DEBUG] startTime: "$cleanedStartTime"');
      print('[DEBUG] arrivalDate: "$cleanedArrivalDate"');
      print('[DEBUG] endTime: "$cleanedEndTime"');

      if (cleanedStartTime.isEmpty ||
          cleanedEndTime.isEmpty ||
          cleanedDepartureDate.isEmpty ||
          cleanedArrivalDate.isEmpty) {
        print('[ERROR] One or more datetime fields are empty.');
        return 'N/A';
      }

      final startDateTime =
          format.parse('$cleanedDepartureDate $cleanedStartTime');
      var endDateTime = format.parse('$cleanedArrivalDate $cleanedEndTime');

      print('[DEBUG] Parsed startDateTime: $startDateTime');
      print('[DEBUG] Parsed endDateTime: $endDateTime');

      if (endDateTime.isBefore(startDateTime)) {
        endDateTime = endDateTime.add(Duration(days: 1));
        print(
            '[DEBUG] endDateTime was before startDateTime, adjusted: $endDateTime');
      }

      final duration = endDateTime.difference(startDateTime);
      final hours = duration.inHours;
      final minutes = duration.inMinutes.remainder(60);

      print(
          '[DEBUG] Duration: ${duration.inMinutes} minutes ($hours h, $minutes m)');

      if (hours > 0 && minutes > 0) {
        return '${hours}h ${minutes}m';
      } else if (hours > 0) {
        return '${hours}h';
      } else {
        return '${minutes}m';
      }
    } catch (e) {
      print('[EXCEPTION] Error calculating travel time: $e');
      return 'N/A';
    }
  }

  /// Constructs the full, absolute URL for the bus image.
  String get fullImageUrl {
    // If the image path from the API is empty, return an empty string.
    if (image.isEmpty) {
      return '';
    }

    // Combine the server's base URL with the storage path and the image's relative path.
    return '$baseimageUrl/storage/$image';
  }
}
