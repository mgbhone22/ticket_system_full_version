import 'dart:convert';
import 'package:ticket_flutter/api/api_constant.dart';
import 'package:http/http.dart' as http;
import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:ticket_flutter/models/bus_model.dart';
import 'package:ticket_flutter/screens/ticket/ticket_screen.dart';
import 'package:ticket_flutter/widgets/common/bus_class_chip_widget.dart';
import 'package:ticket_flutter/widgets/common/bus_info_row_widget.dart';
import 'package:ticket_flutter/widgets/common/bus_notice_row_widget.dart';
import 'package:ticket_flutter/widgets/common/bus_service_row_widget.dart';
import 'package:ticket_flutter/widgets/common/bus_title_card_widget.dart';
import 'package:ticket_flutter/widgets/payment/bill_category_widget.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart'; // SharedPreferences ကို import လုပ်ပါ

class Payment extends StatelessWidget {
  final TripInfo tripInfo;
  final int numberOfSeats;
  final Set<int> chosenSeats;

  final String userName;
  final String userPhoneNumber;
  final String chosenGender;
  final String chosenPassengerType;
  final String notes;
  const Payment(
      {super.key,
      required this.tripInfo,
      required this.chosenSeats,
      required this.chosenGender,
      required this.chosenPassengerType,
      required this.userName,
      required this.numberOfSeats,
      required this.notes,
      required this.userPhoneNumber});

  @override
  Widget build(BuildContext context) {
    return PayAndReviewScreen(
      tripInfo: tripInfo,
      userName: userName,
      userPhoneNumber: userPhoneNumber,
      chosenGender: chosenGender,
      chosenPassengerType: chosenPassengerType,
      notes: notes,
      chosenSeats: chosenSeats,
      numberOfSeats: numberOfSeats,
    );
  }
}

class PayAndReviewScreen extends StatefulWidget {
  final TripInfo tripInfo;
  final String userName;
  final String userPhoneNumber, chosenGender, chosenPassengerType, notes;

  final int numberOfSeats;

  final Set<int> chosenSeats;
  const PayAndReviewScreen({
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
  State<PayAndReviewScreen> createState() => _PayAndReviewScreenState();
}

class _PayAndReviewScreenState extends State<PayAndReviewScreen> {
  bool _isHeaderExpanded = false;
  final TextEditingController _amountController = TextEditingController();
  late final TextEditingController _phoneNumberController;
  late final FocusNode _phoneFocusNode;
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  int? _userId;

  @override
  void initState() {
    super.initState();
    _phoneFocusNode = FocusNode();
    final totalPrice = widget.tripInfo.price * widget.chosenSeats.length;
    _amountController.text = totalPrice.toString();
    _phoneNumberController =
        TextEditingController(text: widget.userPhoneNumber);

    _loadUserId();
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final dynamic userIdValue = prefs.get('user_id');

    if (userIdValue is int) {
      setState(() {
        _userId = userIdValue;
      });
    } else if (userIdValue is String) {
      setState(() {
        _userId = int.tryParse(userIdValue);
      });
    } else {
      setState(() {
        _userId = null;
      });
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _phoneFocusNode.dispose();
    _phoneNumberController.dispose();
    super.dispose();
  }

  void _showPaymentModal(BuildContext context, String paymentMethodLabel,
      String paymentImagePath) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            void handlePayment() async {
              if (!_formKey.currentState!.validate()) {
                return;
              }

              setModalState(() => _isLoading = true);
              _phoneFocusNode.unfocus();

              final bookingData = {
                'trip_id': widget.tripInfo.id,
                'flight_name': widget.tripInfo.busName,
                'start_location': widget.tripInfo.startLocation,
                'end_location': widget.tripInfo.endLocation,
                'departure_date': DateFormat('yyyy-MM-dd')
                    .format(DateTime.parse(widget.tripInfo.departureDate)),
                'departure_time': widget.tripInfo.startTime,
                'price_per_seat': widget.tripInfo.price,
                'user_name': widget.userName,
                'user_phone_number': widget.userPhoneNumber,
                'gender': widget.chosenGender,
                'passenger_type': widget.chosenPassengerType,
                'notes': widget.notes,
                'chosen_seats': widget.chosenSeats.toList(),
                'number_of_seats': widget.numberOfSeats,
                'total_price':
                    widget.tripInfo.price * widget.chosenSeats.length,
                'payment_method': paymentMethodLabel,
                'payment_phone_number': _phoneNumberController.text.trim(),
                if (_userId != null) 'user_id': _userId,
              };

              try {
                final String baseUrl1 = baseUrl;
                final url = Uri.parse('$baseUrl1/bookings');

                final response = await http.post(
                  url,
                  headers: {
                    'Content-Type': 'application/json; charset=UTF-8',
                    'Accept': 'application/json',
                  },
                  body: jsonEncode(bookingData),
                );

                if (!context.mounted) return;

                if (response.statusCode == 201) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TicketScreen(
                        tripInfo: widget.tripInfo,
                        numberOfSeats: widget.numberOfSeats,
                        chosenSeats: widget.chosenSeats,
                        userName: widget.userName,
                        userPhoneNumber: widget.userPhoneNumber,
                        chosenGender: widget.chosenGender,
                        chosenPassengerType: widget.chosenPassengerType,
                        notes: widget.notes,
                      ),
                    ),
                    (Route<dynamic> route) => false,
                  );
                } else {
                  final errorData = jsonDecode(response.body);
                  final errorMessage =
                      errorData['message'] ?? 'An unknown error occurred.';
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Booking Failed: $errorMessage'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Could not connect to the server. Please check your connection.'),
                    backgroundColor: Colors.red,
                  ),
                );
              } finally {
                setModalState(() => _isLoading = false);
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                ),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 40,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Image.asset(paymentImagePath,
                                  height: 40, width: 40),
                              const SizedBox(width: 12),
                              Text('Pay with $paymentMethodLabel',
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16.0),
                            decoration: BoxDecoration(
                                color: kPrimaryColor.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: kPrimaryColor.withOpacity(0.2))),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'TOTAL AMOUNT',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade600,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${_amountController.text} KS',
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: kPrimaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.blue),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.phone_android_outlined,
                                    color: Colors.blue.shade700, size: 24),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "ငွေပေးချေမှုအတွက် အသုံးပြုမည့် ဖုန်းနံပါတ်",
                                        style: TextStyle(
                                          color: Colors.grey.shade700,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      TextFormField(
                                        controller: _phoneNumberController,
                                        keyboardType: TextInputType.phone,
                                        focusNode: _phoneFocusNode,
                                        decoration: const InputDecoration(
                                          isDense: true,
                                          contentPadding: EdgeInsets.symmetric(
                                              vertical: 2.0),
                                          border: InputBorder.none,
                                          hintText: 'Enter phone number',
                                          hintStyle: TextStyle(
                                            fontWeight: FontWeight.normal,
                                            fontSize: 16,
                                            color: Colors.grey,
                                          ),
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: Colors.black87,
                                        ),
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return 'Phone number is required!';
                                          } else if (!RegExp(r'^(?:09)\d{7,9}$')
                                              .hasMatch(value.trim())) {
                                            return 'Enter a valid Myanmar phone number!';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : handlePayment,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kPrimaryColor,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              child: _isLoading
                                  ? const CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    )
                                  : const Text('Confirm Payment',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> billCategories = [
      {'image': 'images/wave.jpg', 'label': 'Wave Pay'},
      {'image': 'images/kbz.png', 'label': 'K Pay'},
      {'image': 'images/aya.jpg', 'label': 'AYA Pay'},
      {'image': 'images/cblogo.png', 'label': 'CB Pay'},
      {'image': 'images/ap.jpg', 'label': 'A+ Pay'},
      {'image': 'images/uab.jpg', 'label': 'Uab Pay'},
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Confirm & Pay',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: kPrimaryColor,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              Column(
                children: [
                  const SizedBox(height: 80),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text("Select a payment method:",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: GridView.builder(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.9,
                        ),
                        itemCount: billCategories.length,
                        itemBuilder: (context, index) {
                          final category = billCategories[index];
                          return BillCategoryCard(
                            imagePath: category['image']!,
                            label: category['label']!,
                            onTap: () {
                              _showPaymentModal(context, category['label']!,
                                  category['image']!);
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
              _buildTripOverviewHeader(constraints.maxHeight),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTripOverviewHeader(double maxHeight) {
    final DateTime departureDateTime =
        DateTime.parse(widget.tripInfo.departureDate);
    final String formattedDate =
        DateFormat('MMM d, yyyy').format(departureDateTime);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      height: _isHeaderExpanded ? maxHeight : 80.0,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.network(
                  widget.tripInfo.fullImageUrl,
                  width: 55,
                  height: 55,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.flight_sharp,
                        color: Colors.grey, size: 40);
                  },
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                              child: Text(widget.tripInfo.startLocation,
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                  overflow: TextOverflow.ellipsis)),
                          const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6.0),
                              child: Icon(Icons.arrow_right_alt,
                                  color: Colors.grey, size: 20)),
                          Flexible(
                              child: Text(widget.tripInfo.endLocation,
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                  overflow: TextOverflow.ellipsis)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(formattedDate,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey)),
                    ],
                  ),
                ),
                Material(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () =>
                        setState(() => _isHeaderExpanded = !_isHeaderExpanded),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      child: Row(
                        children: [
                          const Text('Details',
                              style: TextStyle(
                                  color: kPrimaryColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14)),
                          const SizedBox(width: 2),
                          AnimatedRotation(
                              turns: _isHeaderExpanded ? 0.5 : 0,
                              duration: const Duration(milliseconds: 300),
                              child: const Icon(Icons.arrow_drop_down,
                                  color: kPrimaryColor, size: 22)),
                        ],
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
          if (_isHeaderExpanded)
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 24.0),
                  child: Column(
                    children: [
                      const Divider(height: 1),
                      const SizedBox(height: 16),
                      buildTitledCard(title: "Flight Detail", children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            children: [
                              Icon(Icons.flight_sharp,
                                  color: kPrimaryColor, size: 20),
                              const SizedBox(width: 16),
                              Text("AirLine",
                                  style: TextStyle(
                                      color: Colors.black, fontSize: 14)),
                              const Spacer(),
                              Text(widget.tripInfo.busName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            children: [
                              Icon(Icons.pin_outlined,
                                  color: kPrimaryColor, size: 20),
                              const SizedBox(width: 16),
                              Text("Flight_No",
                                  style: TextStyle(
                                      color: Colors.black, fontSize: 14)),
                              const Spacer(),
                              Text(widget.tripInfo.busNumber,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15)),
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
                                  style: TextStyle(
                                      color: Colors.black, fontSize: 14)),
                              const Spacer(),
                              buildClassChip(widget.tripInfo.classType),
                            ],
                          ),
                        ),
                      ]),
                      const SizedBox(height: 16),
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
                      const SizedBox(height: 16),
                      buildTitledCard(title: "Route Detail", children: [
                        buildInfoRow(Icons.my_location_outlined, "Origin",
                            widget.tripInfo.startLocation),
                        buildInfoRow(Icons.location_on_outlined, "Destination",
                            widget.tripInfo.endLocation),
                      ]),
                      const SizedBox(height: 16),
                      buildTitledCard(title: "Passenger Details", children: [
                        buildInfoRow(
                            Icons.person_outline, "Full Name", widget.userName),
                        buildInfoRow(Icons.phone_outlined, "Phone Number",
                            widget.userPhoneNumber),
                        buildInfoRow(Icons.wc, "Gender", widget.chosenGender),
                        buildInfoRow(Icons.people_outline, "Passenger Type",
                            widget.chosenPassengerType),
                        if (widget.notes.isNotEmpty)
                          buildInfoRow(
                              Icons.notes_outlined, "Notes", widget.notes,
                              isNote: true),
                      ]),
                      const SizedBox(height: 16),
                      buildTitledCard(title: "Booking Details", children: [
                        buildInfoRow(Icons.calendar_today_outlined,
                            "Departure Date", formattedDate),
                        buildInfoRow(
                          Icons.access_time,
                          "Departure Time",
                          DateFormat("h:mm a").format(
                            DateFormat("HH:mm:ss")
                                .parse(widget.tripInfo.startTime),
                          ),
                        ),
                        buildInfoRow(Icons.event_seat_outlined, "Seat Number",
                            widget.chosenSeats.join(', ')),
                        buildInfoRow(
                          Icons.confirmation_number_outlined,
                          "Total Seats",
                          '${widget.numberOfSeats} ${widget.numberOfSeats == 1 ? "Seat" : "Seats"}',
                        ),
                      ]),
                      const SizedBox(height: 16),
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
                                      padding:
                                          const EdgeInsets.only(bottom: 8.0),
                                      child: buildNoticeRow(
                                        icon: Icons.campaign_outlined,
                                        color: kDarkRedColor,
                                        text: text,
                                      ),
                                    ))
                                .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            )
        ],
      ),
    );
  }
}
