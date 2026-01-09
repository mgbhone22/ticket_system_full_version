// lib/screens/bus_screen.dart

import 'package:ticket_flutter/api/services/data_service.dart';
import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:ticket_flutter/models/bus_model.dart';
import 'package:ticket_flutter/screens/home/city_Selection_Screen.dart';
import 'package:ticket_flutter/widgets/bus/trip_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FlightScreen extends StatefulWidget {
  final String fromCity;
  final String toCity;
  final DateTime departureDate;
  final String flightClass;
  final int numberOfSeats;

  const FlightScreen({
    super.key,
    required this.fromCity,
    required this.toCity,
    required this.departureDate,
    required this.flightClass,
    required this.numberOfSeats,
  });

  @override
  State<FlightScreen> createState() => FlightScreenState();
}

class FlightScreenState extends State<FlightScreen> {
  // --- State Variables ---
  late DateTime selectedDate;
  late int numberOfSeats;
  late TextEditingController fromController;
  late TextEditingController toController;
  late String selectedFlightClass;
  bool _isHeaderExpandedInModal = false;
  String _selectedSortOption = 'ALL';
  final ScrollController _dateScrollController = ScrollController();
  List<TripInfo> _allTrips = [];
  List<TripInfo> _filteredTrips = [];
  bool _isLoadingTrips = true;
  List<Map<String, String>> _cities = [];
  bool _isLoadingCities = true;
  Map<String, int> _tripCounts = {'ALL': 0, 'Morning': 0, 'Night': 0};
  final Map<String, GlobalKey> _sortOptionKeys = {
    'ALL': GlobalKey(),
    'Morning': GlobalKey(),
    'Night': GlobalKey(),
  };
  double _indicatorWidth = 0.0;
  double _indicatorPosition = 0.0;
  late List<DateTime> dates;
  final List<String> _flightClasses = const ['Standard', 'VIP'];

  @override
  void initState() {
    super.initState();
    fromController = TextEditingController(text: widget.fromCity);
    toController = TextEditingController(text: widget.toCity);
    selectedDate = widget.departureDate;
    selectedFlightClass = widget.flightClass;
    numberOfSeats = widget.numberOfSeats;
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    dates = List.generate(7, (index) => today.add(Duration(days: index)));

    _loadInitialData();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateIndicatorPosition();
      _scrollToSelectedDate();
    });
  }

  @override
  void dispose() {
    fromController.dispose();
    toController.dispose();
    _dateScrollController.dispose();
    super.dispose();
  }

  // --- Data & Logic Functions ---

  /// Page စတင်ချိန်တွင် လိုအပ်သော data များကို ဆွဲထုတ်ရန် function
  Future<void> _loadInitialData() async {
    // Cities data ကို အရင်ဆွဲပါမယ်။
    try {
      final citiesData = await ApiService.fetchCities();
      if (mounted) {
        setState(() {
          _cities = citiesData;
          _isLoadingCities = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
        setState(() => _isLoadingCities = false);
      }
    }

    // Trips (Ways) data ကို ဆွဲပါမယ်။
    try {
      final tripsData = await ApiService.fetchWays();
      if (mounted) {
        setState(() {
          _allTrips = tripsData;
          _isLoadingTrips = false;
        });
        // Data ရပြီဆိုမှ filter လုပ်ငန်းစဥ်များကို စတင်ပါမယ်။
        _updateResults();
      }
    } catch (e) {
      if (mounted) {
        print("Error fetching trips: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
        setState(() => _isLoadingTrips = false);
      }
    }
  }

  /// *** အဓိက အပြောင်းအလဲ (၁) ***
  /// Filter နှင့် Count လုပ်ငန်းစဥ်များကို တစ်စုတစ်စည်းတည်းခေါ်ရန် Helper function
  void _updateResults() {
    final baseFiltered = _performBaseFiltering();
    _applySortFilter(baseFiltered);
    _calculateTripCounts(baseFiltered);
    _updateIndicatorPosition();
  }

  /// *** အဓိက အပြောင်းအလဲ (၂) ***
  /// Location, Date, Class filter လုပ်ငန်းစဥ်များကို တစ်နေရာတည်းမှာပဲ လုပ်ဆောင်ရန် function အသစ်
  List<TripInfo> _performBaseFiltering() {
    // --- DEBUG MESSAGE အသစ် ---
    print('\n--- PERFORMING BASE FILTERS ---');
    print('Total trips available: ${_allTrips.length}');
    print(
        'Filtering with From: "${fromController.text}", To: "${toController.text}"');
    print(
        'Filtering with Date: "${DateFormat('yyyy-MM-dd').format(selectedDate)}"');
    print('Filtering with Flight Class: "$selectedFlightClass"');
    // -------------------------

    final DateFormat apiDateFormat = DateFormat('yyyy-MM-dd');

    // 1. Location အလိုက် filter
    List<TripInfo> locationFiltered = _allTrips.where((trip) {
      return trip.startLocation.toLowerCase() ==
              fromController.text.toLowerCase() &&
          trip.endLocation.toLowerCase() == toController.text.toLowerCase();
    }).toList();
    print('-> After location filter: ${locationFiltered.length} trips');

    // 2. Date အလိုက် filter
    List<TripInfo> dateFiltered = locationFiltered.where((trip) {
      try {
        final DateTime tripDate = apiDateFormat.parse(trip.departureDate);
        return tripDate.year == selectedDate.year &&
            tripDate.month == selectedDate.month &&
            tripDate.day == selectedDate.day;
      } catch (e) {
        return false;
      }
    }).toList();
    print('-> After date filter: ${dateFiltered.length} trips');

    // 3. Bus Class အလိုက် filter
    List<TripInfo> classFiltered = dateFiltered
        .where((trip) =>
            trip.classType.toLowerCase() == selectedFlightClass.toLowerCase())
        .toList();
    print('-> After class filter: ${classFiltered.length} trips');

    return classFiltered;
  }

  /// UI မှာပြမယ့် trips တွေကို အချိန် (All/Morning/Night) အလိုက် ထပ်မံ filter လုပ်ရန်
  void _applySortFilter(List<TripInfo> baseFilteredTrips) {
    List<TripInfo> finalFiltered;
    // *** အဓိက အပြောင်းအလဲ (၃) ***
    // 'AM'/'PM' စာသားအစား 24-hour format ဖြင့် တိကျစွာစစ်ဆေးခြင်း
    if (_selectedSortOption == 'Morning') {
      finalFiltered = baseFilteredTrips.where((trip) {
        final hour = int.tryParse(trip.startTime.split(':')[0]) ?? 0;
        return hour < 12; // မနက် ၁၂ နာရီမတိုင်ခင်
      }).toList();
    } else if (_selectedSortOption == 'Night') {
      finalFiltered = baseFilteredTrips.where((trip) {
        final hour = int.tryParse(trip.startTime.split(':')[0]) ?? 0;
        return hour >= 12; // နေ့လည် ၁၂ နာရီနှင့်အထက်
      }).toList();
    } else {
      finalFiltered = baseFilteredTrips;
    }

    print(
        '-> After final sort ($_selectedSortOption): Found ${finalFiltered.length} trips\n');

    setState(() {
      _filteredTrips = finalFiltered;
    });
  }

  /// Trip အရေအတွက်များကို တွက်ချက်ရန်
  void _calculateTripCounts(List<TripInfo> baseFilteredTrips) {
    final morningCount = baseFilteredTrips.where((trip) {
      final hour = int.tryParse(trip.startTime.split(':')[0]) ?? 0;
      return hour < 12;
    }).length;

    final nightCount = baseFilteredTrips.where((trip) {
      final hour = int.tryParse(trip.startTime.split(':')[0]) ?? 0;
      return hour >= 12;
    }).length;

    setState(() {
      _tripCounts = {
        'ALL': baseFilteredTrips.length,
        'Morning': morningCount,
        'Night': nightCount,
      };
    });
  }

  // --- UI Helper Functions ---

  void _scrollToSelectedDate() {
    final int selectedIndex = dates.indexWhere((date) =>
        date.year == selectedDate.year &&
        date.month == selectedDate.month &&
        date.day == selectedDate.day);
    if (selectedIndex != -1) {
      final double itemWidth = 40.0 + 6.0;
      final double scrollOffset = selectedIndex * itemWidth;
      _dateScrollController.animateTo(
        scrollOffset,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void _updateIndicatorPosition() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final RenderBox? renderBox = _sortOptionKeys[_selectedSortOption]
          ?.currentContext
          ?.findRenderObject() as RenderBox?;
      if (renderBox != null && mounted) {
        final Size size = renderBox.size;
        final Offset position = renderBox.localToGlobal(Offset.zero);
        // Find the position relative to the sort options row
        final RenderBox? parentBox = context.findRenderObject() as RenderBox?;
        if (parentBox != null) {
          final Offset parentPosition = parentBox.localToGlobal(Offset.zero);
          setState(() {
            _indicatorWidth = size.width;
            _indicatorPosition = position.dx - parentPosition.dx;
          });
        }
      }
    });
  }

  Future<void> _selectCityInModal(
      {required bool isFrom, required StateSetter modalSetState}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CitySelectionScreen(
          title: isFrom ? 'Select Origin' : 'Select Destination',
          allCities: _cities,
          excludedCity: isFrom ? null : fromController.text,
        ),
      ),
    );

    if (result != null && result is Map<String, String>) {
      setState(() {
        if (isFrom) {
          fromController.text = result['english']!;
          if (fromController.text == toController.text) {
            toController.text = '';
          }
        } else {
          toController.text = result['english']!;
        }
        _updateResults(); // Refactored call
      });
      modalSetState(() {});
    }
  }

  Future<void> _selectDateForModal(
      BuildContext context, StateSetter modalSetState) async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: selectedDate,
        firstDate: today,
        lastDate: today.add(const Duration(days: 13)),
        builder: (context, child) {
          return Theme(
              data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.light(
                      primary: kPrimaryColor, onPrimary: Colors.white),
                  textButtonTheme: TextButtonThemeData(
                      style: TextButton.styleFrom(
                          foregroundColor: kPrimaryColor))),
              child: child!);
        });
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        _updateResults(); // Refactored call
      });
      modalSetState(() {});
    }
  }

  void _showClassSelectionSheetInModal(StateSetter modalSetState) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.35,
          minChildSize: 0.25,
          maxChildSize: 0.9,
          expand: true,
          builder: (BuildContext context, ScrollController scrollController) {
            return Container(
              decoration: const BoxDecoration(
                  color: Color(0xFFF3F6F9),
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20.0),
                      topRight: Radius.circular(20.0))),
              child: Column(
                children: [
                  Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Container(
                          height: 4,
                          width: 40,
                          decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(2)))),
                  Container(
                      width: double.infinity,
                      color: kPrimaryColor,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 15.0),
                      child: const Text('Select Flight Class',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: kWhiteColor))),
                  ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: _flightClasses.length,
                    itemBuilder: (context, index) {
                      final flightClass = _flightClasses[index];
                      return Column(
                        children: [
                          ListTile(
                            title: Text(flightClass,
                                style: const TextStyle(fontSize: 16)),
                            onTap: () {
                              setState(() {
                                selectedFlightClass = flightClass;
                                _updateResults(); // Refactored call
                              });
                              modalSetState(() {});
                              Navigator.pop(context);
                            },
                            trailing: selectedFlightClass.toLowerCase() ==
                                    flightClass.toLowerCase()
                                ? const Icon(Icons.check_circle,
                                    color: kPrimaryColor)
                                : null,
                          ),
                          const Divider(height: 1),
                        ],
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- Widgets ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F9),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Available Trips',
            style: TextStyle(color: Colors.white)),
        backgroundColor: kPrimaryColor,
        elevation: 0,
        centerTitle: false,
      ),
      body: Column(
        children: [
          _buildTripOverviewHeader(),
          const SizedBox(height: 8),
          _buildHorizontalDatePicker(),
          const SizedBox(height: 8),
          _buildSortOptions(),
          const SizedBox(height: 8),
          Expanded(
            child: _isLoadingTrips
                ? const Center(
                    child: CircularProgressIndicator(color: kPrimaryColor))
                : _filteredTrips.isEmpty
                    ? const Center(
                        child: Text('No trips available for this selection.',
                            style: TextStyle(fontSize: 16, color: Colors.grey)))
                    : ListView.builder(
                        physics: const ClampingScrollPhysics(),
                        padding: const EdgeInsets.all(16.0),
                        itemCount: _filteredTrips.length,
                        itemBuilder: (context, index) {
                          return TripCard(
                            key: ObjectKey(_filteredTrips[index]),
                            trip: _filteredTrips[index],
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildTripOverviewHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        fromController.text,
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.0),
                      child: Icon(Icons.arrow_right_alt,
                          color: Colors.grey, size: 20),
                    ),
                    Flexible(
                      child: Text(
                        toController.text,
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
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(DateFormat('MMM dd, EEEE', 'en').format(selectedDate),
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey)),
                    const SizedBox(width: 8),
                    const Icon(Icons.circle, size: 5, color: Colors.grey),
                    const SizedBox(width: 8),
                    Text(selectedFlightClass,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey)),
                    const SizedBox(width: 8),
                    const Icon(Icons.circle, size: 5, color: Colors.grey),
                    const SizedBox(width: 8),
                    Flexible(
                        child: Text(
                            '$numberOfSeats Seat${numberOfSeats > 1 ? 's' : ''}',
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey))),
                  ],
                ),
              ],
            ),
          ),
          Material(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: _isLoadingCities
                  ? null
                  : () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (BuildContext context) {
                          return StatefulBuilder(builder: (BuildContext context,
                              StateSetter modalSetState) {
                            return Padding(
                              padding: EdgeInsets.only(
                                  bottom:
                                      MediaQuery.of(context).viewInsets.bottom),
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF3F6F9),
                                  borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(20.0),
                                      topRight: Radius.circular(20.0)),
                                ),
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      height: 4,
                                      width: 40,
                                      decoration: BoxDecoration(
                                          color: Colors.grey.shade300,
                                          borderRadius:
                                              BorderRadius.circular(2)),
                                      margin:
                                          const EdgeInsets.only(bottom: 16.0),
                                    ),
                                    _buildPickerCard(
                                      icon: Icons.send_rounded,
                                      label: 'From',
                                      value: fromController.text,
                                      onTap: () => _selectCityInModal(
                                          isFrom: true,
                                          modalSetState: modalSetState),
                                    ),
                                    _buildPickerCard(
                                      icon: Icons.location_on,
                                      label: 'To',
                                      value: toController.text,
                                      onTap: () => _selectCityInModal(
                                          isFrom: false,
                                          modalSetState: modalSetState),
                                    ),
                                    _buildPickerCard(
                                      icon: Icons.calendar_today,
                                      label: 'Departure',
                                      value: DateFormat('dd MMM, EEEE', 'en')
                                          .format(selectedDate),
                                      onTap: () => _selectDateForModal(
                                          context, modalSetState),
                                    ),
                                    _buildPickerCard(
                                      icon: Icons.people,
                                      label: 'Flight Class',
                                      value: selectedFlightClass,
                                      onTap: () =>
                                          _showClassSelectionSheetInModal(
                                              modalSetState),
                                    ),
                                    _buildPickerCard(
                                      icon: Icons.event_seat,
                                      label: 'Number of Seats',
                                      value:
                                          '$numberOfSeats Seat${numberOfSeats > 1 ? 's' : ''}',
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          _buildSeatStepperButton(
                                              icon: Icons.remove,
                                              onPressed: numberOfSeats > 1
                                                  ? () {
                                                      setState(() =>
                                                          numberOfSeats--);
                                                      modalSetState(() {});
                                                    }
                                                  : null),
                                          const SizedBox(width: 12),
                                          Text('$numberOfSeats',
                                              style: const TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold)),
                                          const SizedBox(width: 12),
                                          _buildSeatStepperButton(
                                              icon: Icons.add,
                                              onPressed: numberOfSeats < 4
                                                  ? () {
                                                      setState(() =>
                                                          numberOfSeats++);
                                                      modalSetState(() {});
                                                    }
                                                  : null),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 55,
                                      child: ElevatedButton(
                                        onPressed: () => Navigator.pop(context),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: kPrimaryColor,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10.0)),
                                          elevation: 5,
                                        ),
                                        child: const Text('Search Flight',
                                            style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold)),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                ),
                              ),
                            );
                          });
                        },
                      ).whenComplete(() {
                        setState(() {
                          _isHeaderExpandedInModal = false;
                        });
                      });
                      setState(() {
                        _isHeaderExpandedInModal = !_isHeaderExpandedInModal;
                      });
                    },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                child: Row(
                  children: [
                    _isLoadingCities
                        ? const SizedBox(
                            height: 14,
                            width: 14,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: kPrimaryColor))
                        : const Text('Edit',
                            style: TextStyle(
                                color: kPrimaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 14)),
                    const SizedBox(width: 2),
                    AnimatedRotation(
                      turns: _isHeaderExpandedInModal ? 0.5 : 0,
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
          final bool isSelected = date.year == selectedDate.year &&
              date.month == selectedDate.month &&
              date.day == selectedDate.day;
          final bool isFirstItem = index == 0;

          return Padding(
            key: ValueKey('date_${date.day}_${date.month}'),
            padding: EdgeInsets.only(left: isFirstItem ? 16.0 : 0, right: 6.0),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedDate = date;
                  _updateResults(); // Refactored call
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

  Widget _buildSortOptions() {
    return Container(
      color: Colors.white,
      height: 50,
      child: Stack(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSortOptionItem('ALL', 'ALL'),
              _buildSortOptionItem('Morning', 'Morning'),
              _buildSortOptionItem('Night', 'Night'),
            ],
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            left: _indicatorPosition,
            bottom: 0,
            child: Container(
                height: 2.0, width: _indicatorWidth, color: kPrimaryColor),
          ),
        ],
      ),
    );
  }

  Widget _buildSortOptionItem(String displayOption, String originalKey) {
    final bool isSelected = _selectedSortOption == originalKey;
    final int count = _tripCounts[originalKey] ?? 0;

    return Expanded(
      child: GestureDetector(
        key: _sortOptionKeys[originalKey],
        onTap: () {
          setState(() {
            _selectedSortOption = originalKey;
            _updateResults(); // Refactored call
          });
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  displayOption,
                  style: TextStyle(
                    color: isSelected ? kPrimaryColor : Colors.grey.shade600,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '($count)',
                  style: TextStyle(
                    color: isSelected ? kPrimaryColor : Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPickerCard({
    required IconData icon,
    required String label,
    String? value,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    final bool hasValue = value != null && value.isNotEmpty;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final double iconSize = screenWidth * 0.055;
    final double labelFontSize = screenWidth * 0.032;
    final double valueFontSize = screenWidth * 0.042;
    final double cardContentHeight = screenHeight * 0.055;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        margin: const EdgeInsets.only(bottom: 12.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey[700], size: iconSize),
            SizedBox(width: screenWidth * 0.03),
            Expanded(
              child: SizedBox(
                height: cardContentHeight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (hasValue)
                      Text(label,
                          style: TextStyle(
                              fontSize: labelFontSize, color: Colors.grey[600]),
                          softWrap: false,
                          overflow: TextOverflow.ellipsis),
                    if (hasValue) SizedBox(height: screenHeight * 0.003),
                    Text(
                      hasValue ? value : label,
                      style: TextStyle(
                        fontSize: valueFontSize,
                        fontWeight: FontWeight.bold,
                        color: hasValue ? Colors.black87 : Colors.grey.shade600,
                      ),
                      softWrap: true,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ),
            if (trailing != null)
              trailing
            else if (onTap != null)
              Icon(Icons.arrow_drop_down,
                  color: Colors.grey[700], size: iconSize),
          ],
        ),
      ),
    );
  }

  Widget _buildSeatStepperButton(
      {required IconData icon, required VoidCallback? onPressed}) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double buttonSize = screenWidth * 0.08;
    final double iconSize = screenWidth * 0.05;

    return Container(
      width: buttonSize,
      height: buttonSize,
      decoration: BoxDecoration(
        color:
            onPressed != null ? const Color(0xFF3F51B5) : Colors.grey.shade300,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        alignment: Alignment.center,
        icon: Icon(icon, color: Colors.white, size: iconSize),
        onPressed: onPressed,
      ),
    );
  }
}
