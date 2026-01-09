// file: lib/screens/splash_screen.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ticket_flutter/screens/login/login_screen.dart';
import 'package:ticket_flutter/screens/main_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Screen ပေါ်လာပြီးမှ navigation logic ကိုစတင်ရန်
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkLoginStatusAndNavigate();
    });
  }

  Future<void> _checkLoginStatusAndNavigate() async {
    // အနည်းဆုံး ၂ စက္ကန့် splash screen ကိုပြသရန် (UI/UX အတွက်)
    await Future.delayed(const Duration(seconds: 2));

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('user_token');

    // Widget ကဆက်ရှိနေသေးမှသာ navigate လုပ်ရန်
    if (!mounted) return;

    if (token != null && token.isNotEmpty) {
      // Token ရှိလျှင် MainScreen သို့
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    } else {
      // Token မရှိလျှင် LoginScreen သို့
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // သင့် app logo ကိုပြသရန်
            Image.asset(
              'images/R.png', // သင့် icon.jpg ရှိရာ path ကိုသေချာစစ်ပါ
              height: 150, // logo အရွယ်အစားကို လိုသလိုညှိပါ
            ),
            const SizedBox(height: 24),
            const Text(
              'Ticket Booking',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 48),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
            ),
          ],
        ),
      ),
    );
  }
}
