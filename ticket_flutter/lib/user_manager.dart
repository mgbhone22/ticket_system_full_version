import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserManager {
  // Singleton instance
  static final UserManager _instance = UserManager._internal();
  factory UserManager() => _instance;
  UserManager._internal();

  // User data
  Map<String, dynamic>? _userData;
  String? _token;

  // ValueNotifier for user data
  final ValueNotifier<Map<String, String?>> userDataNotifier =
      ValueNotifier<Map<String, String?>>({});

  // Initialize from SharedPreferences
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final userDataString = prefs.getString('user_data');
    _token = prefs.getString('user_token');

    if (userDataString != null) {
      _userData = jsonDecode(userDataString);
      _notifyUserData();
    }
  }

  // Set user data after login
  Future<void> updateUserData(Map<String, dynamic> userData) async {
    _userData = userData;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', jsonEncode(userData));
    _notifyUserData();
  }

  Future<void> setToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_token', token);
  }

  // Getters
  // ✅ Getter syntax ကို ပိုကောင်းအောင် မွမ်းမံထား
  Map<String, dynamic>? get userData =>
      _userData; // getUserData() မှ ပြောင်းထား
  String? get token => _token; // getToken() မှ ပြောင်းထား

  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  String? get userName => _userData?['name'];
  String? get userEmail => _userData?['email'];
  String? get userProfilePhotoUrl => _userData?['profile_image'];

  int? get userId {
    if (_userData == null || _userData!['id'] == null) {
      return null;
    }
    return int.tryParse(_userData!['id'].toString());
  }

  // Notify listeners when user data changes
  void _notifyUserData() {
    userDataNotifier.value = {
      'name': userName,
      'email': userEmail,
      'profile_image': _userData?['profile_image'] as String?,
    };
  }

  // Logout function
  Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_token');
    await prefs.remove('user_data');
    _userData = null;
    _token = null;
    _notifyUserData(); // notify clear
  }
}
