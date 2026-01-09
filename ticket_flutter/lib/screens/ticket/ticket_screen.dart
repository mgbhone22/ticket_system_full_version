import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:ticket_flutter/models/bus_model.dart';
import 'package:ticket_flutter/screens/main_screen.dart';
import 'package:ticket_flutter/widgets/common/bus_info_row_widget.dart';
import 'package:ticket_flutter/widgets/common/bus_notice_row_widget.dart';
import 'package:ticket_flutter/widgets/common/bus_service_row_widget.dart';
import 'package:ticket_flutter/widgets/common/bus_title_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TicketScreen extends StatefulWidget {
  final TripInfo tripInfo;
  final int numberOfSeats;
  final Set<int> chosenSeats;

  final String userName;
  final String userPhoneNumber;
  final String chosenGender;
  final String chosenPassengerType;
  final String notes;

  const TicketScreen({
    super.key,
    required this.tripInfo,
    required this.chosenSeats,
    required this.chosenGender,
    required this.chosenPassengerType,
    required this.userName,
    required this.numberOfSeats,
    required this.notes,
    required this.userPhoneNumber,
  });

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  @override
  Widget build(BuildContext context) {
    final DateTime departureDateTime =
        DateTime.parse(widget.tripInfo.departureDate);
    final String formattedDate =
        DateFormat('MMM d, yyyy').format(departureDateTime);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Payment Successful',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: kPrimaryColor,
        elevation: 0.5,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        child: Column(
          children: [
            buildTitledCard(
              title: "Your Payment Successful",
              children: [
                const Text(
                  "Thank you for your booking! Your ticket has been confirmed.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: Colors.black87),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green),
                    ),
                    child: const Icon(
                      Icons.check_circle_outline,
                      size: 150,
                      color: Colors.green,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
            const SizedBox(height: 24),
            buildTitledCard(
              title: "Flight Details",
              children: [
                buildInfoRow(
                    Icons.flight_sharp, "Air Line", widget.tripInfo.busName),
                buildInfoRow(Icons.pin, "Flight_No", widget.tripInfo.busNumber),
                buildInfoRow(Icons.star, "Class", widget.tripInfo.classType),
              ],
            ),
            const SizedBox(height: 24),
            buildTitledCard(
              title: "Services & Amenities",
              children: [
                Wrap(
                  spacing: 16.0,
                  runSpacing: 10.0,
                  children: widget.tripInfo.services
                      .map((service) => buildServiceChip(service))
                      .toList(),
                )
              ],
            ),
            const SizedBox(height: 24),
            buildTitledCard(
              title: "Route Details",
              children: [
                buildInfoRow(Icons.my_location_outlined, "Origin",
                    widget.tripInfo.startLocation),
                buildInfoRow(Icons.location_on_outlined, "Destination",
                    widget.tripInfo.endLocation),
              ],
            ),
            const SizedBox(height: 24),
            buildTitledCard(
              title: "Passenger Details",
              children: [
                buildInfoRow(
                    Icons.person_outline, "Full Name", widget.userName),
                buildInfoRow(Icons.phone_outlined, "Phone Number",
                    widget.userPhoneNumber),
                buildInfoRow(Icons.wc, "Gender", widget.chosenGender),
                buildInfoRow(Icons.people_outline, "Passenger Type",
                    widget.chosenPassengerType),
              ],
            ),
            const SizedBox(height: 24),
            buildTitledCard(
              title: "Booking Details",
              children: [
                buildInfoRow(Icons.calendar_today_outlined, "Departure Date",
                    formattedDate),
                buildInfoRow(Icons.access_time, "Departure Time",
                    widget.tripInfo.startTime),
                buildInfoRow(Icons.event_seat_outlined, "Seats",
                    widget.chosenSeats.join(', ')),
                buildInfoRow(Icons.confirmation_number_outlined, "Total Seats",
                    '${widget.numberOfSeats} Seat(s)'),
                if (widget.notes.isNotEmpty)
                  buildInfoRow(Icons.notes_outlined, "Notes", widget.notes,
                      isNote: true),
              ],
            ),
            const SizedBox(height: 24),
            buildTitledCard(
              title: "Important Notices",
              children: widget.tripInfo.notice.isEmpty
                  ? [
                      const Text("No special notices for this trip.",
                          style: TextStyle(color: Colors.grey))
                    ]
                  : widget.tripInfo.notice
                      .split('\n')
                      .where((line) => line.trim().isNotEmpty)
                      .map((text) => Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: buildNoticeRow(
                              icon: Icons.campaign_outlined,
                              color: kDarkRedColor,
                              text: text,
                            ),
                          ))
                      .toList(),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // ## API နှင့်ချိတ်ဆက်ထားသည့်အတွက် အောက်ပါ logic များကို ဖယ်ရှားလိုက်ပါသည် ##
                  // >> Local (static) list ထဲသို့ ticket အသစ်ထည့်တော့မည်မဟုတ်ပါ။
                  // >> "My Bookings" screen ကိုရောက်သောအခါ API မှ data ကို အသစ်ပြန်ဆွဲပြီးပြသပါမည်။

                  // final newBookedTicket = BusTicket(...);  <- REMOVED
                  // BusTicketListScreen.addTicket(newBookedTicket); <- REMOVED

                  // "My Bookings" tab သို့ တိုက်ရိုက်သွားပါ
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const MainScreen(
                          initialIndex: 1), // Go to "My Bookings" tab
                    ),
                    (Route<dynamic> route) =>
                        false, // Clear the navigation stack
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text("Done",
                    style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
