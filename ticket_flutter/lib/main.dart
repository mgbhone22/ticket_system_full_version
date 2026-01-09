// file: lib/main.dart

// import 'package:ticket_flutter/screens/auth_check_screen.dart';
import 'package:ticket_flutter/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

// --- ၁။ UserManager ကို import လုပ်ပါ ---
import 'package:ticket_flutter/user_manager.dart'; // သင့် user_manager.dart file ရဲ့ path ကို သေချာစစ်ပါ

void main() async {
  // App စမ run ခင် Flutter bindings တွေကို အရင်ဆုံး initialization လုပ်ပါ။
  WidgetsFlutterBinding.ensureInitialized();

  // DateFormat ကို အသုံးပြုနိုင်ရန် ကြိုတင်ပြင်ဆင်ခြင်း
  await initializeDateFormatting('en_US', null);

  // --- ၂။ ဒီတစ်ကြောင်းက အရေးကြီးဆုံးပါ ---
  // App စတင်ချိန်မှာ SharedPreferences ကနေ data ကို UserManager ထဲသို့ ကြိုတင် load လုပ်ပါ
  await UserManager()
      .init(); // loadUserData() အစား init() ကို ပြောင်းလဲအသုံးပြုလိုက်သည်

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bus Ticket Booking',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto', // Example font
      ),
      debugShowCheckedModeBanner: false,
      // App ရဲ့ ပထမဆုံး screen ကို AuthCheckScreen သို့ သတ်မှတ်ပါ
      home: const SplashScreen(),
    );
  }
}
