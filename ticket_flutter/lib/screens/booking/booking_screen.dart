import 'dart:async';
import 'dart:convert';
import 'package:ticket_flutter/api/api_constant.dart';
import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:ticket_flutter/screens/booking/booking_detail_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

// =========================================================================
// SECTION 1: CONSTANTS & DEFINITIONS
// =========================================================================

const String baseimageUrl1 = "$baseimageUrl/storage/";

// =========================================================================
// SECTION 2: USER MANAGER
// =========================================================================
class UserManager {
  static final UserManager _instance = UserManager._internal();
  factory UserManager() => _instance;
  UserManager._internal();

  Map<String, dynamic>? _userData;
  String? _token;

  final ValueNotifier<Map<String, String?>> userDataNotifier =
      ValueNotifier<Map<String, String?>>({});

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final userDataString = prefs.getString('user_data');
    _token = prefs.getString('user_token');

    if (userDataString != null) {
      _userData = jsonDecode(userDataString);
      _notifyUserData();
    }
  }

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

  Map<String, dynamic>? get userData => _userData;
  String? get token => _token;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  String? get userName => _userData?['name'];
  String? get userEmail => _userData?['email'];

  int? get userId {
    if (_userData == null || _userData!['user_id'] == null) {
      return null;
    }
    return int.tryParse(_userData!['user_id'].toString());
  }

  void _notifyUserData() {
    userDataNotifier.value = {
      'name': userName,
      'email': userEmail,
    };
  }

  Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_token');
    await prefs.remove('user_data');
    _userData = null;
    _token = null;
    _notifyUserData();
  }
}

// =========================================================================
// SECTION 3: API SERVICE
// =========================================================================
class ApiService {
  Future<List<BusTicket>> fetchBookedTickets(int userId) async {
    try {
      final String dynamicApiUrl = "$baseUrl/users/$userId";
      final response = await http
          .get(Uri.parse(dynamicApiUrl))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse =
            json.decode(utf8.decode(response.bodyBytes));

        final apiData = jsonResponse['data'] as Map<String, dynamic>?;

        if (apiData == null || apiData['bookings'] == null) {
          return [];
        }

        final String userName = apiData['name'] as String;
        final List<dynamic> bookingsList = apiData['bookings'] as List<dynamic>;

        return bookingsList.map((bookingJson) {
          return BusTicket.fromBookingJson(bookingJson as Map<String, dynamic>,
              userName: userName);
        }).toList();
      } else {
        throw Exception(
            'Failed to load tickets. Status code: ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Network request timed out. Please try again.');
    } catch (e) {
      throw Exception('An error occurred while fetching tickets: $e');
    }
  }
}

// =========================================================================
// SECTION 4: MODEL CLASSES
// =========================================================================
class TripDetails {
  final int id;
  final String busName;
  final String busNumber;
  final String startLocation;
  final String endLocation;
  final String startTime;
  final String endTime;
  final String classType;
  final int totalSeats;
  final String departureDate;
  final String arrivalDate;
  final String imageUrl;
  final List<String> services;
  final String notice;

  TripDetails({
    required this.id,
    required this.busName,
    required this.busNumber,
    required this.startLocation,
    required this.endLocation,
    required this.startTime,
    required this.endTime,
    required this.classType,
    required this.totalSeats,
    required this.departureDate,
    required this.arrivalDate,
    required this.imageUrl,
    required this.services,
    required this.notice,
  });

  factory TripDetails.fromWayScheduleJson(Map<String, dynamic> json) {
    final way = json['way'] as Map<String, dynamic>? ?? {};

    List<String> servicesList = [];
    final servicesString = way['bus_service'] as String?;
    if (servicesString != null && servicesString.isNotEmpty) {
      try {
        final decodedList = jsonDecode(servicesString) as List;
        servicesList = decodedList.map((item) => item.toString()).toList();
      } catch (e) {
        if (kDebugMode) {
          print("Error decoding bus_service: $e");
        }
      }
    }

    return TripDetails(
      id: int.tryParse(way['id'].toString()) ?? 0,
      busName: way['flight_name'] as String? ?? 'Unknown Bus',
      busNumber: way['flight_number'] as String? ?? 'N/A',
      startLocation: way['origin'] as String? ?? 'Unknown',
      endLocation: way['destination'] as String? ?? 'Unknown',
      startTime: json['departure_time'] as String? ?? '',
      endTime: json['arrival_time'] as String? ?? '',
      classType: way['flight_type'] as String? ?? 'Standard',
      departureDate: json['departure_date'] as String? ?? '',
      arrivalDate: json['arrival_date'] as String? ?? '',
      imageUrl: way['flight_image'] as String? ?? '',
      services: servicesList,
      notice: way['flight_notice'] as String? ?? '',
      totalSeats: 45,
    );
  }

  String get fullImageUrl => imageUrl.isEmpty
      ? ''
      : (imageUrl.startsWith('http') ? imageUrl : baseimageUrl1 + imageUrl);
}

class BusTicket {
  final TripDetails tripInfo;
  final int numberOfSeats;
  final Set<int> chosenSeats;
  final String userName;
  final String userPhoneNumber;
  final String chosenGender;
  final String chosenPassengerType;
  final String notes;
  final String status;
  final int totalPrice;
  final String ticketid;

  const BusTicket({
    required this.tripInfo,
    required this.chosenSeats,
    required this.userName,
    required this.numberOfSeats,
    required this.userPhoneNumber,
    required this.chosenGender,
    required this.chosenPassengerType,
    required this.notes,
    required this.totalPrice,
    this.status = "accepted",
    required this.ticketid,
  });

  factory BusTicket.fromBookingJson(Map<String, dynamic> json,
      {required String userName}) {
    final seatsList = json['booked_seats'] as List<dynamic>? ?? [];
    final Set<int> seats = seatsList
        .map((seat) =>
            int.tryParse((seat as Map)['seat_number'].toString()) ?? 0)
        .toSet();

    final paymentsList = json['payments'] as List<dynamic>? ?? [];
    int calculatedTotalPrice = 0;
    if (paymentsList.isNotEmpty) {
      for (var payment in paymentsList) {
        if (payment != null && (payment as Map).containsKey('amount')) {
          final double? parsedAmount =
              double.tryParse((payment)['amount'].toString());
          if (parsedAmount != null) {
            calculatedTotalPrice += parsedAmount.toInt();
          }
        }
      }
    }

    final firstSeat = seatsList.isNotEmpty ? seatsList.first : {};
    final String userPhoneNumber =
        firstSeat['passenger_phone'] as String? ?? 'N/A';
    final String chosenGender = firstSeat['gender'] as String? ?? 'N/A';
    final String chosenPassengerType =
        firstSeat['passenger_type'] as String? ?? 'Adult';
    final String notes = firstSeat['note'] as String? ?? 'N/A';

    return BusTicket(
      tripInfo: TripDetails.fromWayScheduleJson(
          json['wayschedule'] as Map<String, dynamic>? ?? {}),
      chosenSeats: seats,
      userName: userName,
      numberOfSeats: seats.length,
      userPhoneNumber: userPhoneNumber,
      chosenGender: chosenGender,
      chosenPassengerType: chosenPassengerType,
      notes: notes,
      status: "accepted",
      totalPrice: calculatedTotalPrice,
      ticketid: json['ticket_id']?.toString() ?? 'N/A',
    );
  }
}

// =========================================================================
// SECTION 5: MAIN LIST SCREEN WIDGET
// =========================================================================
class BusTicketListScreen extends StatefulWidget {
  const BusTicketListScreen({super.key});

  @override
  State<BusTicketListScreen> createState() => _BusTicketListScreenState();
}

class _BusTicketListScreenState extends State<BusTicketListScreen> {
  late final ScrollController _dateScrollController;
  late DateTime selectedDate;
  late List<DateTime> dates;
  // ✅ ပြင်ဆင်ချက်: Data ကို asynchronous သတ်မှတ်ရန်အတွက် nullable type `?` ကို အသုံးပြုသည်။
  Future<List<BusTicket>>? _ticketsFuture;

  @override
  void initState() {
    super.initState();
    _dateScrollController = ScrollController();
    selectedDate = DateTime.now();
    dates = List<DateTime>.generate(
        30, (i) => DateTime.now().add(Duration(days: i)));
    // ✅ ပြင်ဆင်ချက်: `initState` ထဲမှာ စာရင်းကို စတင် Load လုပ်သည်။
    _refreshTickets();
  }

  // ✅ ပြင်ဆင်ချက်: Data ကို Fetch လုပ်ပြီး `setState` နဲ့ Future ကို ပြန်သတ်မှတ်ပေးမယ့် function အသစ်။
  Future<void> _refreshTickets() async {
    // UserManager ကို စတင်အသုံးပြုဖို့ စောင့်ဆိုင်းပါ။
    await UserManager().init();
    final int? userId = UserManager().userId;
    // `setState` ကိုသုံးခြင်းဖြင့် UI ကို Refresh လုပ်ပေးသည်။
    setState(() {
      if (userId == null) {
        // userId မရှိရင် error future တစ်ခု သတ်မှတ်ပေးပါ။
        _ticketsFuture =
            Future.error('Login information not found. Please log in again.');
      } else {
        // userId ရှိရင်တော့ tickets တွေကို fetch လုပ်ပါ။
        _ticketsFuture = ApiService().fetchBookedTickets(userId);
      }
    });
  }

  @override
  void dispose() {
    _dateScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          const SizedBox(height: 5),
          _buildHorizontalDatePicker(),
          const SizedBox(height: 10),
          Expanded(
            // ✅ ပြင်ဆင်ချက်: `RefreshIndicator` ကို ထည့်သွင်းသည်။
            // User က စာရင်းကို အပေါ်ကနေ ဆွဲချလိုက်တဲ့အခါ `_refreshTickets` function ကို ပြန်ခေါ်ပေးသည်။
            child: RefreshIndicator(
              onRefresh: _refreshTickets,
              color: kPrimaryColor,
              child: FutureBuilder<List<BusTicket>>(
                future: _ticketsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting ||
                      _ticketsFuture == null) {
                    return const Center(
                        child: CircularProgressIndicator(color: kPrimaryColor));
                  }
                  if (snapshot.hasError) {
                    String errorMessage = snapshot.error.toString();
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline,
                                color: Colors.red.shade400, size: 50),
                            const SizedBox(height: 16),
                            const Text(
                              'An Error Occurred',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              errorMessage,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey.shade700),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text('You have no booked tickets.'),
                    );
                  }

                  final allApiTickets = snapshot.data!;
                  final filteredTickets = allApiTickets.where((ticket) {
                    if (ticket.tripInfo.departureDate.isEmpty) return false;
                    final departureDate =
                        DateTime.tryParse(ticket.tripInfo.departureDate);
                    if (departureDate == null) return false;

                    return DateUtils.isSameDay(departureDate, selectedDate);
                  }).toList();

                  if (filteredTickets.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20.0),
                        child: Text(
                          'No tickets found for this date. Try another day!',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(top: 5.0),
                    itemCount: filteredTickets.length,
                    itemBuilder: (context, index) {
                      return BusTicketCard(ticket: filteredTickets[index]);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalDatePicker() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        controller: _dateScrollController,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: dates.length,
        itemBuilder: (context, index) {
          final date = dates[index];
          final bool isSelected = DateUtils.isSameDay(date, selectedDate);
          final bool isFirstItem = index == 0;

          return Padding(
            key: ValueKey(date.toIso8601String()),
            padding: EdgeInsets.only(left: isFirstItem ? 16.0 : 0, right: 6.0),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedDate = date;
                });
              },
              child: Container(
                width: 40,
                decoration: BoxDecoration(
                  color: isSelected ? kPrimaryColor : Colors.white,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                      color: isSelected ? kPrimaryColor : Colors.grey.shade300,
                      width: 1.5),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      DateFormat('E', 'en').format(date),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : kPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      DateFormat('dd').format(date),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : kPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// =========================================================================
// SECTION 6: CARD WIDGET (For the list)
// =========================================================================
class BusTicketCard extends StatelessWidget {
  final BusTicket ticket;

  const BusTicketCard({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    final DateTime? departureDateTime =
        DateTime.tryParse(ticket.tripInfo.departureDate);
    final String formattedDate = departureDateTime != null
        ? DateFormat('MMM d, yyyy').format(departureDateTime)
        : 'Invalid Date';

    final DateTime? parsedStartTime =
        DateFormat("HH:mm:ss").tryParse(ticket.tripInfo.startTime);
    final String formattedStartTime = parsedStartTime != null
        ? DateFormat("h:mm a").format(parsedStartTime)
        : 'N/A';

    final DateTime? parsedEndTime =
        DateFormat("HH:mm:ss").tryParse(ticket.tripInfo.endTime);
    final String formattedEndTime = parsedEndTime != null
        ? DateFormat("h:mm a").format(parsedEndTime)
        : 'N/A';

    final Color statusColor = ticket.status.toLowerCase() == 'accepted'
        ? Colors.green
        : Colors.blueGrey;

    const TextStyle commonTextStyle =
        TextStyle(fontSize: 14, fontWeight: FontWeight.bold);
    const double desiredCommonHeight = 40.0;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.0),
        boxShadow: const [
          BoxShadow(
            color: Color.fromARGB(255, 219, 219, 219),
            spreadRadius: 3,
            blurRadius: 60,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.0),
                  child: Image.network(
                    ticket.tripInfo.fullImageUrl,
                    width: 80,
                    height: 40,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.flight,
                          color: Colors.grey, size: 28);
                    },
                  ),
                ),
                const SizedBox(width: 35.0),
                Expanded(
                  child: Text(
                    formattedDate,
                    style: TextStyle(fontSize: 14.0, color: Colors.grey[600]),
                  ),
                ),
                const SizedBox(width: 18.0),
                ClassTypeChip(classType: ticket.tripInfo.classType),
              ],
            ),
            const Divider(
                height: 15.0, thickness: 1.0, color: Color(0xFFE0E0E0)),
            const SizedBox(height: 5.0),
            JourneyTimeline(
                startTime: formattedStartTime,
                startLocation: ticket.tripInfo.startLocation,
                endTime: formattedEndTime,
                endLocation: ticket.tripInfo.endLocation),
            const SizedBox(height: 5.0),
            const Divider(
                height: 15.0, thickness: 1.0, color: Color(0xFFE0E0E0)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  height: desiredCommonHeight,
                  child: Chip(
                    label: Text(ticket.status,
                        style: commonTextStyle.copyWith(color: Colors.white)),
                    backgroundColor: statusColor,
                    padding: EdgeInsets.zero,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 10.0),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                IntrinsicWidth(
                  child: SizedBox(
                    height: desiredCommonHeight,
                    child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (context) =>
                                  BusTicketScreen(ticket: ticket)));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.0)),
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          minimumSize:
                              const Size.fromHeight(desiredCommonHeight),
                        ),
                        child:
                            const Text('View Details', style: commonTextStyle)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// SECTION 7: HELPER WIDGETS
// =========================================================================
class ClassTypeChip extends StatelessWidget {
  final String classType;
  const ClassTypeChip({super.key, required this.classType});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(
        classType,
        style: const TextStyle(
            color: kPrimaryColor, fontWeight: FontWeight.bold, fontSize: 12),
      ),
      backgroundColor: kPrimaryColor.withOpacity(0.1),
      side: const BorderSide(color: kPrimaryColor, width: 1),
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
    );
  }
}

class JourneyTimeline extends StatelessWidget {
  final String startTime;
  final String startLocation;
  final String endTime;
  final String endLocation;

  const JourneyTimeline({
    super.key,
    required this.startTime,
    required this.startLocation,
    required this.endTime,
    required this.endLocation,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          children: [
            Text(startTime,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 2),
            Text(startLocation, style: const TextStyle(color: Colors.grey)),
          ],
        ),
        const Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: Column(
              children: [
                Icon(Icons.flight, color: Colors.grey, size: 20),
                Divider(color: Colors.grey, thickness: 1),
              ],
            ),
          ),
        ),
        Column(
          children: [
            Text(endTime,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 2),
            Text(endLocation, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ],
    );
  }
}
