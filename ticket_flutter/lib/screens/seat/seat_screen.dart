import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:ticket_flutter/models/bus_model.dart';
import 'package:ticket_flutter/screens/seat/seat_selection_screen.dart';
import 'package:ticket_flutter/screens/user_information/user_information_screen.dart';
import 'package:ticket_flutter/widgets/common/bus_notice_row_widget.dart';
import 'package:ticket_flutter/widgets/seat/bus_legend_widget.dart';
import 'package:ticket_flutter/widgets/seat/driver_bar_widget.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SeatScreen extends StatefulWidget {
  final TripInfo tripInfo;
  final int numberOfSeats;

  const SeatScreen({
    super.key,
    required this.tripInfo,
    required this.numberOfSeats,
  });

  @override
  State<SeatScreen> createState() => _SeatScreenState();
}

enum LayoutItemType { seat, emptySpace, driver, lockedSeat }

class SeatLayoutItem {
  final int id;
  final LayoutItemType type;
  SeatLayoutItem(this.id, this.type);
}

class _SeatScreenState extends State<SeatScreen> {
  final Set<int> _chosenSeats = {};
  late final List<int> _bookedSeats; // Change to late final

  late TextEditingController _fromController;
  late TextEditingController _toController;
  late DateTime _selectedDate;
  bool _isHeaderExpanded = false;

  @override
  void initState() {
    super.initState();
    _fromController =
        TextEditingController(text: widget.tripInfo.startLocation);
    _toController = TextEditingController(text: widget.tripInfo.endLocation);
    _selectedDate =
        DateFormat('yyyy-MM-dd').parse(widget.tripInfo.departureDate);

    // Initialize _bookedSeats with the bookedSeats from the TripInfo object
    _bookedSeats = widget.tripInfo.bookedSeats;
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  SeatState getSeatState(int seatNumber) {
    if (_bookedSeats.contains(seatNumber)) {
      return SeatState.filled;
    } else if (_chosenSeats.contains(seatNumber)) {
      return SeatState.chosen;
    } else if (_chosenSeats.length >= widget.numberOfSeats) {
      return SeatState.disabled;
    } else {
      return SeatState.empty;
    }
  }

  void _onSeatTap(int seatNumber) {
    if (_bookedSeats.contains(seatNumber)) {
      return; // Do nothing if the seat is booked
    }

    setState(() {
      if (_chosenSeats.contains(seatNumber)) {
        _chosenSeats.remove(seatNumber);
      } else {
        if (_chosenSeats.length < widget.numberOfSeats) {
          _chosenSeats.add(seatNumber);
        }
      }
    });
  }

  void _showWarningAlertDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15.0),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 15,
                    offset: const Offset(0, 8)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      vertical: 15.0, horizontal: 24.0),
                  decoration: BoxDecoration(
                    color: kPrimaryColor,
                    borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(15.0),
                        topRight: Radius.circular(15.0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline,
                          color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      const Expanded(
                          child: Text('Attention!',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20))),
                      InkWell(
                        borderRadius: BorderRadius.circular(15),
                        onTap: () => Navigator.of(context).pop(),
                        child: const Padding(
                          padding: EdgeInsets.all(8.0),
                          child:
                              Icon(Icons.close, color: Colors.white, size: 24),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24.0, 20.0, 24.0, 20.0),
                  child: Text(message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 16, color: Colors.black87, height: 1.5)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24.0, 0.0, 24.0, 24.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        elevation: 5,
                      ),
                      child: const Text('Got It!',
                          style: TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold)),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F9),
      appBar: AppBar(
        title: const Text('Select Seats',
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
                  const SizedBox(height: 16),
                  buildLegend(),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 8.0),
                      child: _buildSeatLayout(),
                    ),
                  ),
                  _buildBottomBar(),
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
    final formatCurrency =
        NumberFormat.currency(locale: 'en', symbol: '', decimalDigits: 0);
    final int currentTotalPrice = _chosenSeats.length * widget.tripInfo.price;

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
                    return const Icon(Icons.directions_bus,
                        color: Colors.grey, size: 40);
                  },
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              _fromController.text,
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey.shade800),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6.0),
                            child: Icon(Icons.arrow_right_alt,
                                color: Colors.grey, size: 20),
                          ),
                          Flexible(
                            child: Text(
                              _toController.text,
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey.shade800),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('MMM dd, EEEE', 'en').format(_selectedDate),
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Material(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      setState(() {
                        _isHeaderExpanded = !_isHeaderExpanded;
                      });
                    },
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
                                color: kPrimaryColor, size: 22),
                          ),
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
                                      padding:
                                          const EdgeInsets.only(bottom: 8.0),
                                      child: buildNoticeRow(
                                        icon: Icons.campaign_outlined,
                                        color: Colors.red,
                                        text: text,
                                      ),
                                    ))
                                .toList(),
                      ),
                      const SizedBox(height: 16),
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
                      const SizedBox(height: 16),
                      _buildTitledCard(
                        title: "Booking Summary",
                        children: [
                          _buildDetailRow(Icons.confirmation_number_outlined,
                              "Flight Class", widget.tripInfo.classType),
                          _buildSeatStatusRow(),
                          _buildDetailRow(
                              Icons.price_change_outlined,
                              "Price per Seat",
                              '${formatCurrency.format(widget.tripInfo.price)} KS'),
                          const Divider(height: 24, thickness: 0.5),
                          _buildDetailRow(
                              Icons.monetization_on_outlined,
                              "Total Price",
                              '${formatCurrency.format(currentTotalPrice)} KS',
                              isTotal: true),
                        ],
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

  Widget _buildSelectedSeatsIndicator() {
    final List<int> chosenList = _chosenSeats.toList();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'Selected Seats:',
          style: TextStyle(
              fontSize: 15, color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        Row(
          children: List.generate(widget.numberOfSeats, (index) {
            final bool isSeatChosen = index < chosenList.length;
            final String seatText =
                isSeatChosen ? chosenList[index].toString() : '';

            return Container(
              width: 35,
              height: 35,
              margin: const EdgeInsets.only(left: 6.0),
              decoration: BoxDecoration(
                color: isSeatChosen
                    ? kPrimaryColor.withOpacity(0.9)
                    : Colors.white,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: isSeatChosen ? kPrimaryColor : Colors.grey.shade400,
                ),
              ),
              child: Center(
                child: Text(
                  seatText,
                  style: TextStyle(
                    color: isSeatChosen ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            );
          }),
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

  Widget _buildSeatStatusRow() {
    final String label =
        _chosenSeats.isEmpty ? 'Seats to select' : 'Selected Seats';
    final String value = _chosenSeats.isEmpty
        ? '${widget.numberOfSeats} Seat${widget.numberOfSeats > 1 ? 's' : ''}'
        : '${_chosenSeats.length} / ${widget.numberOfSeats}';

    return _buildDetailRow(Icons.event_seat_outlined, label, value);
  }

  Widget _buildDetailRow(IconData icon, String label, String value,
      {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
      child: Row(
        children: [
          Icon(icon, color: kPrimaryColor, size: 20),
          const SizedBox(width: 12),
          Text('$label:', style: TextStyle(fontSize: 15, color: Colors.black)),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  fontSize: isTotal ? 17 : 15,
                  fontWeight: FontWeight.bold,
                  color: isTotal ? kPrimaryColor : Colors.black87)),
        ],
      ),
    );
  }

  List<List<SeatLayoutItem>> _generateSeatLayout(bool isVip) {
    // Determine the total number of seats and seats per row based on the bus type
    int totalSeats = isVip ? 80 : 120;
    int seatsPerRow = isVip ? 8 : 8;
    int seatCounter = 1;

    List<List<SeatLayoutItem>> layout = [];

    // Add driver bar at the top
    layout.add([SeatLayoutItem(0, LayoutItemType.driver)]);

    // Loop to generate seat rows dynamically
    while (seatCounter <= totalSeats) {
      List<SeatLayoutItem> row = [];

      // Add the seats for the current row
      for (int j = 0; j < seatsPerRow; j++) {
        if (seatCounter > totalSeats) break; // Stop if all seats are placed

        // Check if the current seat is booked from the API data
        if (_bookedSeats.contains(seatCounter)) {
          row.add(SeatLayoutItem(seatCounter, LayoutItemType.lockedSeat));
        } else {
          row.add(SeatLayoutItem(seatCounter, LayoutItemType.seat));
        }
        seatCounter++;
      }

      // Add empty space for aisle
      if (row.isNotEmpty) {
        row.insert(isVip ? 4 : 4, SeatLayoutItem(0, LayoutItemType.emptySpace));
        layout.add(row);
      }
    }

    // Add any remaining seats for the last row
    if (seatCounter <= totalSeats + seatsPerRow) {
      List<SeatLayoutItem> lastRow = [];
      while (seatCounter <= totalSeats) {
        if (_bookedSeats.contains(seatCounter)) {
          lastRow.add(SeatLayoutItem(seatCounter, LayoutItemType.lockedSeat));
        } else {
          lastRow.add(SeatLayoutItem(seatCounter, LayoutItemType.seat));
        }
        seatCounter++;
      }
      if (lastRow.isNotEmpty) {
        lastRow.insert(
            isVip ? 4 : 4, SeatLayoutItem(0, LayoutItemType.emptySpace));
        layout.add(lastRow);
      }
    }

    return layout;
  }

  Widget _buildSeatLayout() {
    final bool isVip = widget.tripInfo.classType.toUpperCase() == 'VIP';
    final List<List<SeatLayoutItem>> currentLayout = _generateSeatLayout(isVip);

    final double seatWidth = isVip ? 35.0 : 35.0;
    final double seatHorizontalMargin = isVip ? 2.0 : 2.0;

    return Column(
      children: currentLayout.map((rowItems) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: rowItems.map((item) {
              if (item.type == LayoutItemType.emptySpace) return const Spacer();
              if (item.type == LayoutItemType.driver) {
                return const Expanded(child: DriverBar());
              }
              return Seat(
                seatNumber: item.id,
                state: getSeatState(item.id),
                onTap: _onSeatTap,
                width: seatWidth,
                horizontalMargin: seatHorizontalMargin,
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBottomBar() {
    final formatCurrency =
        NumberFormat.currency(locale: 'en', symbol: '', decimalDigits: 0);
    final int totalPrice = _chosenSeats.length * widget.tripInfo.price;
    final String seatText =
        (_chosenSeats.isEmpty || _chosenSeats.length == 1) ? 'Seat' : 'Seats';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10.0,
              offset: const Offset(0, -5))
        ],
        borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: kPrimaryColor.withOpacity(0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _buildSelectedSeatsIndicator(),
                if (_chosenSeats.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  const Divider(height: 1, thickness: 0.5),
                  const SizedBox(height: 10),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Price (${_chosenSeats.length} $seatText)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Text(
                      '${formatCurrency.format(totalPrice)} KS',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: kPrimaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (_chosenSeats.length == widget.numberOfSeats) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UserInfo(
                        tripInfo: widget.tripInfo,
                        numberOfSeats: widget.numberOfSeats,
                        chosenSeats: _chosenSeats,
                      ),
                    ),
                  );
                } else {
                  int remainingSeats =
                      widget.numberOfSeats - _chosenSeats.length;
                  String message = remainingSeats > 1
                      ? 'You need to select $remainingSeats more seats to continue.'
                      : 'You need to select 1 more seat to continue.';
                  _showWarningAlertDialog(message);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                disabledBackgroundColor: Colors.grey.shade300,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 4,
              ),
              child: const Text('Continue',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
