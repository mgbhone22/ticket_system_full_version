import 'package:ticket_flutter/api/services/data_service.dart';
import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:ticket_flutter/screens/bus/bus_screen.dart';
import 'package:ticket_flutter/screens/home/city_Selection_Screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// ✅ အဆင့် ၁: ခွဲထုတ်ထားတဲ့ ApiService ကို import လုပ်ပါ

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // State variables များ
  List<Map<String, String>> _citiesData = [];
  bool _isLoading = true;
  String? _fetchError;

  final List<String> _flightClasses = const [
    'Standard',
    'VIP',
  ];

  String? _selectedFromCity;
  String? _selectedToCity;
  DateTime? _selectedDate;
  String? _selectedFlightClass;
  int _selectedSeats = 1;

  final Map<String, String?> _errors = {};

  @override
  void initState() {
    super.initState();
    _fetchCities();
  }

  // ✅ အဆင့် ၂: _fetchCities method ကို ApiService ကို အသုံးပြုရန် ပြင်ဆင်ရေးသားပါ
  Future<void> _fetchCities() async {
    setState(() {
      _isLoading = true;
      _fetchError = null;
    });

    try {
      // ApiService ထဲက static method ကို တိုက်ရိုက်ခေါ်သုံးပါ
      final cities = await ApiService.fetchCities();
      setState(() {
        _citiesData = cities;
        _isLoading = false;
      });
    } catch (e) {
      // ApiService ကတစ်ဆင့်လာတဲ့ error ကို ဒီမှာဖမ်းပြီး UI မှာပြပါ
      setState(() {
        _fetchError = e.toString().replaceFirst(
            'Exception: ', ''); // "Exception: " ဆိုတဲ့စာသားကို ဖြုတ်ပေးပါ
        _isLoading = false;
      });
    }
  }

  Future<void> _selectCity({required bool isFrom}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CitySelectionScreen(
          title: isFrom ? 'Select Origin' : 'Select Destination',
          allCities: _citiesData, // API ကရလာတဲ့ data ကိုသုံးပါ
          excludedCity: isFrom ? null : _selectedFromCity,
        ),
      ),
    );

    if (result != null && result is Map<String, String>) {
      setState(() {
        final selectedCityEnglishName = result['english'];
        if (isFrom) {
          _selectedFromCity = selectedCityEnglishName;
          _errors.remove('from');
          if (_selectedFromCity == _selectedToCity) {
            _selectedToCity = null;
          }
        } else {
          _selectedToCity = selectedCityEnglishName;
          _errors.remove('to');
        }
      });
    }
  }

  String _formatDate(DateTime date) => DateFormat('dd MMM,yyyy').format(date);
  String _getDayOfWeek(DateTime date) => DateFormat('EEEE').format(date);

  Future<void> _selectDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 6)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _errors.remove('date');
      });
    }
  }

  void _showClassSelectionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.25,
          minChildSize: 0.25,
          maxChildSize: 0.25,
          expand: false,
          builder: (BuildContext context, ScrollController scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF3F6F9),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.0),
                  topRight: Radius.circular(20.0),
                ),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Container(
                      height: 4,
                      width: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    color: kPrimaryColor,
                    padding: const EdgeInsets.symmetric(
                        horizontal: kHorizontalPadding, vertical: 15.0),
                    child: const Text(
                      'Select Flight Class',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: kWhiteColor),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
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
                                  _selectedFlightClass = flightClass;
                                  _errors.remove('class');
                                });
                                Navigator.pop(context);
                              },
                              trailing: _selectedFlightClass == flightClass
                                  ? const Icon(Icons.check_circle,
                                      color: kPrimaryColor)
                                  : null,
                            ),
                            const Divider(height: 1),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _decreaseSeats() => setState(() {
        if (_selectedSeats > 1) _selectedSeats--;
      });

  void _increaseSeats() => setState(() {
        if (_selectedSeats < 4) _selectedSeats++;
      });

  void _onSearch() {
    setState(() {
      _errors.clear();
      if (_selectedFromCity == null) {
        _errors['from'] = 'Please select an origin!';
      }
      if (_selectedToCity == null) {
        _errors['to'] = 'Please select a destination!';
      }
      if (_selectedDate == null) {
        _errors['date'] = 'Please select a departure date!';
      }
      if (_selectedFlightClass == null) {
        _errors['class'] = 'Please select a flight class!';
      }
    });

    if (_errors.isEmpty) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => FlightScreen(
            fromCity: _selectedFromCity!,
            toCity: _selectedToCity!,
            departureDate: _selectedDate!,
            flightClass: _selectedFlightClass!,
            numberOfSeats: _selectedSeats,
          ),
        ),
      );
    }
  }

  String _getCityNameForDisplay(String? englishCityName) {
    return englishCityName ?? '';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_fetchError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _fetchError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: kDarkRedColor, fontSize: 16),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _fetchCities,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final double verticalPadding = screenHeight *
        (screenHeight < 600 ? kVerticalSpacingSmall : kVerticalSpacingMedium);

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: kHorizontalPadding,
          vertical: verticalPadding,
        ),
        child: Column(
          children: [
            _buildPickerCard(
              icon: Icons.flight_takeoff_outlined,
              label: 'From',
              value: _getCityNameForDisplay(_selectedFromCity),
              onTap: () => _selectCity(isFrom: true),
              errorText: _errors['from'],
            ),
            SizedBox(height: screenHeight * kVerticalSpacingSmall),
            _buildPickerCard(
              icon: Icons.flight_land_outlined,
              label: 'To',
              value: _getCityNameForDisplay(_selectedToCity),
              onTap: () {
                if (_selectedFromCity == null) {
                  setState(() {
                    _errors['from'] = 'Please select an origin first!';
                  });
                } else {
                  _selectCity(isFrom: false);
                }
              },
              errorText: _errors['to'],
            ),
            SizedBox(height: screenHeight * kVerticalSpacingSmall),
            _buildPickerCard(
              onTap: () => _selectDate(context),
              icon: Icons.calendar_today,
              label: 'Departure',
              value: _selectedDate != null
                  ? '${_formatDate(_selectedDate!)}   ${_getDayOfWeek(_selectedDate!)}'
                  : null,
              errorText: _errors['date'],
            ),
            SizedBox(height: screenHeight * kVerticalSpacingSmall),
            _buildPickerCard(
              onTap: () => _showClassSelectionSheet(context),
              icon: Icons.people,
              label: 'Flight Class',
              value: _selectedFlightClass,
              errorText: _errors['class'],
            ),
            SizedBox(height: screenHeight * kVerticalSpacingSmall),
            _buildPickerCard(
              icon: Icons.event_seat,
              label: 'Number of Seats',
              value: '$_selectedSeats Seat${_selectedSeats > 1 ? 's' : ''}',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildSeatStepperButton(
                    icon: Icons.remove,
                    onPressed: _selectedSeats > 1 ? _decreaseSeats : null,
                  ),
                  SizedBox(width: screenWidth * 0.05),
                  Text(
                    '$_selectedSeats',
                    style: TextStyle(
                      fontSize: screenWidth * 0.05,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.04),
                  _buildSeatStepperButton(
                    icon: Icons.add,
                    onPressed: _selectedSeats < 4 ? _increaseSeats : null,
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * kVerticalSpacingMedium),
            SizedBox(
              width: double.infinity,
              height: screenHeight * 0.07,
              child: ElevatedButton(
                onPressed: _onSearch,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(
                  'Search Flight',
                  style: TextStyle(
                    fontSize: screenWidth * 0.05,
                    fontWeight: FontWeight.bold,
                    color: kWhiteColor,
                  ),
                ),
              ),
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
    String? errorText,
    bool isEnabled = true,
  }) {
    final bool hasValue = value != null && value.isNotEmpty;
    final bool hasError = errorText != null && errorText.isNotEmpty;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final double iconSize = screenWidth * kIconSizeFactor;
    final double labelFontSize = screenWidth * 0.032;
    final double valueFontSize = screenWidth * 0.042;
    final double errorFontSize = screenWidth * 0.038;
    final double cardContentHeight = screenHeight * kCardContentHeightFactor;

    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: kHorizontalPadding, vertical: 8.0),
        decoration: BoxDecoration(
          color: isEnabled ? kWhiteColor : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(10),
          border:
              hasError ? Border.all(color: kDarkRedColor, width: 1.2) : null,
          boxShadow: hasError
              ? null
              : [
                  BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 5)
                ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey[700], size: iconSize),
            SizedBox(width: screenWidth * 0.03),
            Expanded(
              child: SizedBox(
                height: cardContentHeight,
                child: hasError
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          errorText,
                          style: TextStyle(
                              color: kDarkRedColor,
                              fontSize: errorFontSize,
                              fontWeight: FontWeight.w500),
                          softWrap: true,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (hasValue)
                            Text(
                              label,
                              style: TextStyle(
                                  fontSize: labelFontSize,
                                  color: Colors.grey[600]),
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          if (hasValue) SizedBox(height: screenHeight * 0.003),
                          Text(
                            hasValue ? value : label,
                            style: TextStyle(
                              fontSize: valueFontSize,
                              fontWeight: FontWeight.bold,
                              color: isEnabled
                                  ? (hasValue
                                      ? Colors.black87
                                      : Colors.grey.shade600)
                                  : Colors.grey.shade500,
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
    final double buttonSize = screenWidth * kSeatStepperButtonSizeFactor;
    final double iconSize = screenWidth * kIconSizeFactor;

    return Container(
      width: buttonSize,
      height: buttonSize,
      decoration: BoxDecoration(
        color: onPressed != null ? kPrimaryColor : kLightGreyColor,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: kWhiteColor, size: iconSize),
        onPressed: onPressed,
      ),
    );
  }
}
