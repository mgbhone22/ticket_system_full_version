import 'dart:convert';
import 'package:ticket_flutter/api/api_constant.dart';
import 'package:http/http.dart' as http;

class AuthService {
  // Header တွေဖန်တီးဖို့ Helper function
  static Map<String, String> _getHeaders({String? token}) {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
    };
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// User Registration
  Future<http.Response> registerUser(String name, String email, String password,
      String passwordConfirmation) async {
    final url = Uri.parse('$baseUrl/register');

    final response = await http.post(
      url,
      headers: _getHeaders(),
      body: jsonEncode(<String, String>{
        'name': name,
        'email': email,
        'password': password,
        // --- FIXED: Key name changed to 'password_confirmation' to match Laravel's 'confirmed' rule ---
        'password_confirmation': passwordConfirmation,
      }),
    );
    return response;
  }

  /// User Login
  Future<http.Response> loginUser(String email, String password) async {
    final url = Uri.parse('$baseUrl/login');

    final response = await http.post(
      url,
      headers: _getHeaders(),
      body: jsonEncode(<String, String>{
        'email': email,
        'password': password,
      }),
    );
    return response;
  }

  /// Get User Profile (Token လိုအပ်သည်)
  Future<http.Response> getUserProfile(String token) async {
    final url = Uri.parse('$baseUrl/profile');
    final response = await http.get(
      url,
      headers: _getHeaders(token: token),
    );
    return response;
  }

  /// User Logout (Token လိုအပ်သည်)
  Future<http.Response> logoutUser(String token) async {
    final url = Uri.parse('$baseUrl/logout');
    final response = await http.post(
      url,
      headers: _getHeaders(token: token),
    );
    return response;
  }
}
