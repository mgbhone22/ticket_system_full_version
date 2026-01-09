// --- BottomNavigation Widget ---
import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:flutter/material.dart';

class BottomNavigation extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const BottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  State<BottomNavigation> createState() => _BottomNavigationState();
}

class _BottomNavigationState extends State<BottomNavigation> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kWhiteColor, // Set background to white
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, -2), // changes position of shadow
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(0), // No rounded corners at the top
          topRight: Radius.circular(0), // No rounded corners at the top
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: widget.selectedIndex,
        onTap: widget.onItemSelected,
        backgroundColor:
            kWhiteColor, // Ensure the internal background is also white
        elevation: 0, // Remove default elevation as we have our own shadow
        type: BottomNavigationBarType.fixed, // Ensures all labels are visible
        selectedItemColor: kPrimaryColor, // Color for the selected item
        unselectedItemColor:
            Colors.grey.shade600, // Slightly darker grey for better visibility
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12, // Adjust font size as needed
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 11, // Adjust font size as needed
        ),
        selectedIconTheme:
            const IconThemeData(size: 28), // Larger icon for selected
        unselectedIconTheme:
            const IconThemeData(size: 24), // Smaller icon for unselected
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long), // More appropriate icon for History
            label: 'Booking',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
