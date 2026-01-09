// lib/api/services/data_service.dart

import 'dart:convert';
import 'package:ticket_flutter/api/api_constant.dart';
import 'package:ticket_flutter/models/bus_model.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // ❗️ သင့် Local IP Address အမှန်ကို ပြန်ထည့်ပါ
  // Android Emulator သုံးလျှင် 'http://10.0.2.2:8000/api' ကိုသုံးပါ

  static Future<List<Map<String, String>>> fetchCities() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/cities'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> decodedJson = json.decode(response.body);
        final List<dynamic> cityData = decodedJson['data'];

        return cityData.map((city) {
          const cityNameKey = 'city_name';
          return {
            'english': (city[cityNameKey] ?? 'Unknown City').toString(),
            'myanmar': (city[cityNameKey] ?? 'Unknown City').toString(),
          };
        }).toList();
      } else {
        throw Exception(
            'Failed to load cities. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      print("Error in fetchCities: $e");
      throw Exception('Failed to fetch or parse city data.');
    }
  }

  static Future<List<TripInfo>> fetchWays() async {
    try {
      final waysResponse = await http.get(Uri.parse('$baseUrl/ways'));

      if (waysResponse.statusCode != 200) {
        throw Exception('Failed to load ways: ${waysResponse.statusCode}');
      }

      final String responseBody = waysResponse.body;
      print('API Response: $responseBody'); // <- ဒီလိုင်းကို ထည့်ပြီး စစ်ပါ

      final List<dynamic> waysJson = jsonDecode(responseBody)['data'];
      List<TripInfo> allTrips = [];

      for (var wayData in waysJson) {
        if (wayData['way_schedules'] != null &&
            wayData['way_schedules'] is List) {
          List<dynamic> schedules = wayData['way_schedules'];

          for (var scheduleData in schedules) {
            final Map<String, dynamic> combinedData = {
              ...wayData,
              ...scheduleData,
            };

            // booked_seats ကို သီးခြားစီ စစ်ဆေးရန် ပြင်ဆင်လိုက်သော code
            final dynamic bookedSeatsJson = combinedData['booked_seats'];
            if (bookedSeatsJson != null && bookedSeatsJson is List) {
              print(
                  'Processing booked seats for schedule ID: ${combinedData['way_schedule_id']}');
              for (var seat in bookedSeatsJson) {
                print('  - Booked Seat: $seat');
              }
            }

            // Debugging အတွက်
            print(
                'Combined Data for schedule: $combinedData'); // <- ဒီလိုင်းကို ထည့်ပြီး စစ်ပါ
            print(
                'Seats Available from API: ${combinedData['seats_available']}'); // <- ဒီလိုင်းကို ထည့်ပြီး စစ်ပါ

            allTrips.add(TripInfo.fromJson(combinedData));
          }
        }
      }
      return allTrips;
    } catch (e) {
      print('Error in fetchWays: $e');
      throw Exception(
          'Failed to fetch trip data. Please check your connection.');
    }
  }
}
