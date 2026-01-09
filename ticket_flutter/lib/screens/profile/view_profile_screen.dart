import 'package:flutter/material.dart';
import 'package:ticket_flutter/constants/colors/color_constants.dart';
import '../../user_manager.dart'; // UserManager ကို import လုပ်ပါ

class ViewProfileScreen extends StatefulWidget {
  const ViewProfileScreen({super.key});

  @override
  State<ViewProfileScreen> createState() => _ViewProfileScreenState();
}

class _ViewProfileScreenState extends State<ViewProfileScreen> {
  Map<String, dynamic>? _user; // User data အတွက် variable

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // User data ကို UserManager မှ ရယူရန်
  void _loadUserData() {
    setState(() {
      // ✅ **ပြင်ဆင်ထားသော အပိုင်း** ✅
      // getUserData() မှ userData သို့ ပြောင်းထား
      _user = UserManager().userData;
    });
  }

  @override
  Widget build(BuildContext context) {
    // User data ရှိမှသာ ပြသရန်
    if (_user == null) {
      // data မရှိသေးရင် Loading Indicator ဒါမှမဟုတ် Message ပြနိုင်ပါတယ်
      return Scaffold(
        appBar: AppBar(title: const Text('My Profile')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text("Loading profile..."),
            ],
          ),
        ),
      );
    }

    // data ကို variable ထဲ ထုတ်ယူပါ
    final String name = _user!['name'] ?? 'N/A';
    final String email = _user!['email'] ?? 'N/A';
    final String photoUrl = _user!['profile_image'] ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('My Profile'),
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [kPrimaryColor.withOpacity(0.9), kPrimaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: Column(
          children: [
            // --- Profile Header Section ---
            _buildProfileHeader(context, name, email, photoUrl),
            const SizedBox(height: 40),

            // --- Account Information Section ---
            _buildSectionTitle(context, 'Personal Information'),
            _buildInfoCard(
              context,
              children: [
                _buildInfoRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Name',
                  value: name,
                ),
                const Divider(indent: 52, height: 1),
                _buildInfoRow(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: email,
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // A helper widget to build the user profile header
  Widget _buildProfileHeader(
      BuildContext context, String name, String email, String photoUrl) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: kPrimaryColor.withOpacity(0.1),
              child: photoUrl.isNotEmpty
                  ? CircleAvatar(
                      radius: 58,
                      backgroundImage: NetworkImage(photoUrl),
                    )
                  : Icon(Icons.person_rounded, size: 70, color: kPrimaryColor),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey.shade200, width: 2),
                ),
                child: Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.grey[600],
                  size: 20,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          name,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          email,
          style: TextStyle(fontSize: 15, color: Colors.grey[600]),
        ),
      ],
    );
  }

  // A helper widget for section titles
  Widget _buildSectionTitle(BuildContext context, String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
        ),
      ),
    );
  }

  // A helper widget to create a reusable card for information
  Widget _buildInfoCard(BuildContext context,
      {required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: children,
        ),
      ),
    );
  }

  // A helper widget for displaying a single row of information
  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 18.0),
      child: Row(
        children: [
          Icon(icon, color: kPrimaryColor, size: 24),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
