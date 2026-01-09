import 'dart:convert';
import 'package:ticket_flutter/api/api_constant.dart';
import 'package:http/http.dart' as http;

class BookingService {
  // Replace with your actual API endpoint URL
  // final String _baseUrl = 'https://your-api-url.com/api';

  Future<Map<String, dynamic>> bookTrip({
    required String token,
    required int userId,
    required int tripId,
    required List<int> seats,
    required String departureDate,
    required int totalPrice,
    required String paymentMethod,
    required String phoneNo,
  }) async {
    final Uri uri = Uri.parse('$baseUrl/bookings');

    final Map<String, dynamic> bookingData = {
      'user_id': userId,
      'trip_id': tripId,
      'seats': seats,
      'departure_date': departureDate,
      'total_price': totalPrice,
      'payment_method': paymentMethod,
      'phone_number': phoneNo,
    };

    print('Booking Request Payload: ${jsonEncode(bookingData)}');

    try {
      final http.Response response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(bookingData),
      );

      print('Booking API Response: ${response.body}');

      if (response.statusCode == 201) {
        // 201 Created is a common status for successful resource creation
        return {'success': true, 'message': 'Booking successful!'};
      } else {
        final Map<String, dynamic> responseBody = jsonDecode(response.body);
        return {
          'success': false,
          'message': responseBody['message'] ?? 'An unknown error occurred.'
        };
      }
    } catch (e) {
      print('Booking API Error: $e');
      return {
        'success': false,
        'message':
            'Failed to connect to the server. Please check your internet connection.'
      };
    }
  }
}
