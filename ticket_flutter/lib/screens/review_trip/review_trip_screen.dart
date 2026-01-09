import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:ticket_flutter/models/bus_model.dart';
import 'package:ticket_flutter/screens/payment/payment_screen.dart';
import 'package:ticket_flutter/widgets/common/bus_class_chip_widget.dart';
import 'package:ticket_flutter/widgets/common/bus_info_row_widget.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Info extends StatefulWidget {
  final TripInfo tripInfo;
  final int numberOfSeats;
  final Set<int> chosenSeats;

  final String userName;
  final String userPhoneNumber;
  final String chosenGender;
  final String chosenPassengerType;
  final String notes;

  const Info({
    super.key,
    required this.tripInfo,
    required this.chosenSeats,
    required this.userName,
    required this.userPhoneNumber,
    required this.chosenGender,
    required this.chosenPassengerType,
    required this.notes,
    required this.numberOfSeats,
  });

  @override
  State<Info> createState() => _TripInfoState();
}

class _TripInfoState extends State<Info> {
  @override
  Widget build(BuildContext context) {
    return BusTicketScreen(
      tripInfo: widget.tripInfo,
      userName: widget.userName,
      userPhoneNumber: widget.userPhoneNumber,
      chosenGender: widget.chosenGender,
      chosenPassengerType: widget.chosenPassengerType,
      notes: widget.notes,
      chosenSeats: widget.chosenSeats,
      numberOfSeats: widget.numberOfSeats,
    );
  }
}

// --- Finalized Premium BusTicketScreen ---
class BusTicketScreen extends StatefulWidget {
  final TripInfo tripInfo;
  final String userName;
  final String userPhoneNumber, chosenGender, chosenPassengerType, notes;

  final int numberOfSeats;

  final Set<int> chosenSeats;
  // final List<String> intermediateStops;

  const BusTicketScreen({
    super.key,
    required this.userName,
    required this.userPhoneNumber,
    required this.chosenSeats,
    required this.chosenGender,
    required this.chosenPassengerType,
    required this.notes,
    required this.numberOfSeats,
    required this.tripInfo,
  });

  @override
  State<BusTicketScreen> createState() => _BusTicketScreenState();
}

class _BusTicketScreenState extends State<BusTicketScreen> {
  @override
  Widget build(BuildContext context) {
    final DateTime departureDateTime =
        DateTime.parse(widget.tripInfo.departureDate);
    // Date ကို လိုချင်တဲ့ format အတိုင်းပြောင်းပါ
    final String formattedDate =
        DateFormat('MMM d, yyyy').format(departureDateTime);

    final String totalPrice =
        '${widget.tripInfo.price * widget.chosenSeats.length}';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Review Your Trip',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: kPrimaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // MODIFIED: Bus Detail Card with half-and-half layout
            _buildTitledCard(title: "Flight Details", children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    Icon(Icons.flight_sharp, color: kPrimaryColor, size: 20),
                    const SizedBox(width: 16),
                    Text("AirLine",
                        style: TextStyle(color: Colors.black, fontSize: 14)),
                    const Spacer(),
                    Text(widget.tripInfo.busName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    Icon(Icons.pin_outlined, color: kPrimaryColor, size: 20),
                    const SizedBox(width: 16),
                    Text("Flight_No",
                        style: TextStyle(color: Colors.black, fontSize: 14)),
                    const Spacer(),
                    Text(widget.tripInfo.busNumber,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    Icon(Icons.star_border_outlined,
                        color: kPrimaryColor, size: 20),
                    const SizedBox(width: 16),
                    Text("Class",
                        style: TextStyle(color: Colors.black, fontSize: 14)),
                    const Spacer(),
                    buildClassChip(widget.tripInfo.classType),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 24),

            _buildTitledCard(
              title: "Services & Amenities",
              children: [
                Wrap(
                  spacing: 16.0,
                  runSpacing: 10.0,
                  children: widget.tripInfo.services
                      .map((service) => _buildServiceChip(service))
                      .toList(),
                )
              ],
            ),
            const SizedBox(height: 24),

            _buildTitledCard(
              title: "Route Detail",
              children: [
                buildInfoRow(Icons.my_location_outlined, "Origin",
                    widget.tripInfo.startLocation),
                buildInfoRow(Icons.location_on_outlined, "Destination",
                    widget.tripInfo.endLocation),
              ],
            ),
            const SizedBox(height: 24),

            _buildTitledCard(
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

            _buildTitledCard(
              title: "Booking Details",
              children: [
                buildInfoRow(Icons.calendar_today_outlined, "Departure Date",
                    formattedDate),
                buildInfoRow(
                  Icons.access_time,
                  "Departure Time",
                  DateFormat("h:mm a").format(
                    DateFormat("HH:mm:ss").parse(widget.tripInfo.startTime),
                  ),
                ),
                buildInfoRow(Icons.event_seat_outlined, "Seat Number",
                    widget.chosenSeats.join(', ')),
                buildInfoRow(
                  Icons.confirmation_number_outlined,
                  "Total Seats",
                  '${widget.numberOfSeats} ${widget.numberOfSeats == 1 ? "Seat" : "Seats"}',
                ),
                if (widget.notes.isNotEmpty)
                  buildInfoRow(Icons.notes_outlined, "Notes", widget.notes,
                      isNote: true),
              ],
            ),
            const SizedBox(height: 24),

            _buildTitledCard(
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
                            child: _buildNoticeRow(
                              icon: Icons.campaign_outlined,
                              color: kDarkRedColor,
                              text: text,
                            ),
                          ))
                      .toList(),
            ),
            const SizedBox(height: 24),

            buildConfirmationBar(totalPrice: totalPrice, context: context),
          ],
        ),
      ),
    );
  }

  Widget _buildNoticeRow(
      {required IconData icon, required Color color, required String text}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: kDarkRedColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTitledCard(
      {required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: const Color.fromARGB(13, 3, 3, 85),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87)),
          const Divider(height: 24, thickness: 0.5),
          ...children,
        ],
      ),
    );
  }

  Widget _buildServiceChip(String serviceName) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.check_circle, color: Colors.green.shade600, size: 16),
        const SizedBox(width: 6),
        Text(serviceName,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade800)),
      ],
    );
  }

  Widget buildConfirmationBar(
      {required String totalPrice, required BuildContext context}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Total Price",
                  style: TextStyle(color: Colors.grey, fontSize: 14)),
              Text("$totalPrice MMK",
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: kPrimaryColor)),
            ],
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => Payment(
                        tripInfo: widget.tripInfo,
                        numberOfSeats: widget.numberOfSeats,
                        chosenSeats: widget.chosenSeats,
                        userName: widget.userName,
                        userPhoneNumber: widget.userPhoneNumber,
                        chosenGender: widget.chosenGender,
                        chosenPassengerType: widget.chosenPassengerType,
                        notes: widget.notes,
                      )));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              elevation: 2,
            ),
            child: const Row(
              children: [
                Text('Confirm',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
