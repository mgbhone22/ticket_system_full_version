// file: lib/screens/profile/my_profile_screen.dart

import 'package:ticket_flutter/api/services/auth_service.dart';
import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:ticket_flutter/screens/login/login_screen.dart';
import 'package:ticket_flutter/screens/profile/about_app_screen.dart';
import 'package:ticket_flutter/screens/profile/customer_service_screen.dart';
import 'package:ticket_flutter/screens/profile/faq_screen.dart';
import 'package:ticket_flutter/screens/profile/view_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../user_manager.dart'; // UserManager ကို import လုပ်ပါ
import 'edit_profile_screen.dart';

// StatefulWidget အဖြစ် ပြောင်းလဲထားသည်
class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  // UserManager မှ data အပြောင်းအလဲများကို နားထောင်ရန် ValueNotifier ကို အသုံးပြုသည်
  late final ValueNotifier<Map<String, String?>> _userDataNotifier;

  @override
  void initState() {
    super.initState();
    // UserManager singleton ကို ယူပြီး data အပြောင်းအလဲ နားထောင်ရန် notifier ကို သုံးသည်
    _userDataNotifier = UserManager().userDataNotifier;
    // ValueNotifier မှာ listener ထည့်ခြင်းဖြင့် data အသစ်ဝင်လာတိုင်း UI ကို ပြန်ဆွဲရန်
    _userDataNotifier.addListener(_updateUI);
  }

  @override
  void dispose() {
    // Widget ပျက်စီးသွားချိန်တွင် listener ကို ဖယ်ရှားရန် အရေးကြီးသည်
    _userDataNotifier.removeListener(_updateUI);
    super.dispose();
  }

  // Data အပြောင်းအလဲရှိတိုင်း UI ကို rebuild လုပ်ရန်
  void _updateUI() {
    // Widget သည် လက်ရှိ active ဖြစ်နေမှသာ setState ကို ခေါ်ပါ
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    // UserManager ကနေ data ကို တိုက်ရိုက်ယူသုံးပါ (await မလို၊ loading မလို)
    // ValueNotifier မှ update လုပ်ပေးထားသော နောက်ဆုံး data ကို ပြသမည်
    final UserManager userManager = UserManager();
    final userName = userManager.userName;
    final userEmail = userManager.userEmail;
    // ✅ profile_photo_url ကို UserManager မှ ရယူပါ
    final String? profilePhotoUrl = userManager.userData?['profile_image'];

    // ✅ ပုံအတွက် conditional logic
    ImageProvider<Object> profileImage;
    if (profilePhotoUrl != null && profilePhotoUrl.isNotEmpty) {
      // ပုံရှိရင် NetworkImage ကို အသုံးပြုပါ
      profileImage = NetworkImage(profilePhotoUrl);
    } else {
      // ပုံမရှိရင် Default AssetImage ကို အသုံးပြုပါ
      profileImage = const AssetImage('images/R.png');
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding:
                const EdgeInsets.symmetric(horizontal: 20.0, vertical: 25.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ✅ CircleAvatar ရဲ့ backgroundImage ကို ပြောင်းလဲထားသည်
                CircleAvatar(
                  radius: 55,
                  backgroundImage: profileImage,
                  backgroundColor: Colors.grey,
                ),
                const SizedBox(width: 25),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName ?? 'N/A', // တိုက်ရိုက်ပြသ
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        userEmail ?? 'No email', // တိုက်ရိုက်ပြသ
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 45,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).push(MaterialPageRoute(
                                builder: (context) =>
                                    const EditProfileScreen()));
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE53935),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 10),
                            elevation: 3,
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          child: const Text('Edit Profile'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _buildCustomDivider(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildProfileListTile(
                    icon: Icons.person,
                    text: 'View Profile',
                    iconColor: kPrimaryColor,
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => const ViewProfileScreen()));
                    },
                  ),
                  _buildProfileListTile(
                    icon: Icons.support_agent,
                    text: 'Customer Service',
                    iconColor: kPrimaryColor,
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) =>
                              const CustomerServiceScreenV5()));
                    },
                  ),
                  _buildProfileListTile(
                    icon: Icons.help,
                    text: 'FAQs',
                    iconColor: kPrimaryColor,
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => const FaqScreen()));
                    },
                  ),
                  _buildProfileListTile(
                    icon: Icons.info,
                    text: 'About App',
                    iconColor: kPrimaryColor,
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => const AboutAppScreen()));
                    },
                  ),
                  _buildCustomDivider(),
                  _buildProfileListTile(
                    icon: Icons.logout,
                    text: 'Log out',
                    iconColor: Colors.red,
                    textColor: Colors.red,
                    onTap: () =>
                        _handleLogout(context), // context ကို pass လုပ်ပါ
                  ),
                  _buildCustomDivider(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // UI Helper widgets တွေကို ဒီမှာ ဆက်ထားနိုင်ပါတယ်
  Widget _buildProfileListTile({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
    Color? iconColor,
    Color textColor = Colors.black87,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 4.0),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: Icon(icon, color: iconColor ?? Colors.grey[700], size: 24),
        title: Text(
          text,
          style: TextStyle(
            color: textColor,
            fontSize: 16.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 24),
        onTap: onTap,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      ),
    );
  }

  Widget _buildCustomDivider() {
    return Container(
      height: 1.0,
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
      color: Colors.grey[200],
    );
  }

  /// Logout လုပ်ဆောင်ချက်ကို ကိုင်တွယ်ရန် Method
  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE53935).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: Color(0xFFE53935),
                    size: 40,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Ready to Go?',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Are you sure you want to log out from your account?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: Colors.grey.shade300))),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: Colors.grey[800],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE53935),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        child: const Text(
                          'Log Out',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed != true) return;

    // 1. AuthService (လိုအပ်လျှင်)
    final authService = AuthService();
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('user_token');
    if (token != null) {
      try {
        await authService.logoutUser(token);
      } catch (e) {
        // ignore error
      }
    }

    // 2. SharedPreferences data ရှင်းလင်းပါ
    await prefs.remove('user_token');
    await prefs.remove('user_data');

    // 3. UserManager ထဲက data ကိုလည်း ရှင်းလင်းပါ
    UserManager().clearUserData();

    // 4. Login screen ကိုပြန်သွားပါ
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }
}
