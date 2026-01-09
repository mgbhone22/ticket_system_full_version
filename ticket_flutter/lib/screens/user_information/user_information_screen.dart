import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:ticket_flutter/models/bus_model.dart';
import 'package:ticket_flutter/screens/review_trip/review_trip_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class UserInfo extends StatefulWidget {
  final TripInfo tripInfo;
  final int numberOfSeats;
  final Set<int> chosenSeats;

  const UserInfo({
    super.key,
    required this.tripInfo,
    required this.numberOfSeats,
    required this.chosenSeats,
  });

  @override
  State<UserInfo> createState() => _UserInfoState();
}

class _UserInfoState extends State<UserInfo> {
  late TextEditingController _fromController;
  late TextEditingController _toController;
  late DateTime _selectedDate;
  late String _selectedBusClass;
  bool _isHeaderExpanded = false;

  late Set<int> _chosenSeats;

  final TextEditingController _passengerNameController =
      TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _emailAddressController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String? _selectedGender;
  final List<String> _genders = [
    'Male',
    'Female',
    'Male & Female',
  ];

  String? _selectedPassengerType;
  late List<String> _passengerTypes;

  final Map<String, String?> _errors = {};

  late final FocusNode _passengerNameFocusNode;
  late final FocusNode _phoneNumberFocusNode;
  late final FocusNode _emailAddressFocusNode;
  late final FocusNode _notesFocusNode;

  @override
  void initState() {
    super.initState();
    _passengerNameFocusNode = FocusNode();
    _phoneNumberFocusNode = FocusNode();
    _emailAddressFocusNode = FocusNode();
    _notesFocusNode = FocusNode();

    _fromController =
        TextEditingController(text: widget.tripInfo.startLocation);
    _toController = TextEditingController(text: widget.tripInfo.endLocation);
    _selectedDate =
        DateFormat('yyyy-MM-dd').parse(widget.tripInfo.departureDate);
    _selectedBusClass = widget.tripInfo.classType;
    _chosenSeats = Set.from(widget.chosenSeats);

    if (widget.numberOfSeats == 1) {
      _passengerTypes = ['Adult', 'Student'];
    } else {
      _passengerTypes = [
        'Family',
        'Mixed Group',
      ];
    }
  }

  // didChangeDependencies method ကို ဖယ်ရှားလိုက်ပါပြီ။
  // မလိုအပ်တော့ဘဲ ပြဿနာဖြစ်စေနိုင်တဲ့အတွက် ဖယ်ရှားလိုက်တာဖြစ်ပါတယ်။
  // @override
  // void didChangeDependencies() {
  //   super.didChangeDependencies();
  // }

  @override
  void dispose() {
    _passengerNameFocusNode.dispose();
    _phoneNumberFocusNode.dispose();
    _emailAddressFocusNode.dispose();
    _notesFocusNode.dispose();
    _fromController.dispose();
    _toController.dispose();
    _passengerNameController.dispose();
    _phoneNumberController.dispose();
    _emailAddressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double kHorizontalPadding = 16.0;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('User Information',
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
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(kHorizontalPadding),
                      child: _buildFormContent(),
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

  Widget _buildFormContent() {
    final screenHeight = MediaQuery.of(context).size.height;
    final double verticalSpacingSmall = screenHeight * 0.02;
    return Column(
      children: [
        SizedBox(height: verticalSpacingSmall),
        _buildTextFieldContainer(
          icon: Icons.person_outline,
          labelText: "Passenger Name",
          controller: _passengerNameController,
          errorText: _errors['passengerName'],
          maxLength: 25,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\u1000-\u109F ]'))
          ],
          focusNode: _passengerNameFocusNode,
          textInputAction: TextInputAction.next,
          onEditingComplete: () {
            _phoneNumberFocusNode.requestFocus();
          },
        ),
        SizedBox(height: verticalSpacingSmall),
        _buildTextFieldContainer(
          icon: Icons.phone_outlined,
          labelText: "Phone Number",
          controller: _phoneNumberController,
          keyboardType: TextInputType.phone,
          errorText: _errors['phoneNumber'],
          maxLength: 13,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[\d+]')),
          ],
          focusNode: _phoneNumberFocusNode,
          textInputAction: TextInputAction.next,
          onEditingComplete: () {
            _emailAddressFocusNode.requestFocus();
          },
        ),
        SizedBox(height: verticalSpacingSmall),
        _buildTextFieldContainer(
          icon: Icons.email_outlined,
          labelText: "Email Address (Optional)",
          controller: _emailAddressController,
          keyboardType: TextInputType.emailAddress,
          errorText: _errors['emailAddress'],
          focusNode: _emailAddressFocusNode,
          textInputAction: TextInputAction.next,
          onEditingComplete: () {
            _emailAddressFocusNode.unfocus();
          },
        ),
        SizedBox(height: verticalSpacingSmall),
        _buildPickerCard(
          icon: Icons.wc_outlined,
          label: "Gender",
          value: _selectedGender,
          onTap: _showGenderSelectionSheet,
          errorText: _errors['gender'],
        ),
        SizedBox(height: verticalSpacingSmall),
        _buildPickerCard(
          icon: Icons.group_outlined,
          label: "Passenger Type",
          value: _selectedPassengerType,
          onTap: _showPassengerTypeSelectionSheet,
          errorText: _errors['passengerType'],
        ),
        SizedBox(height: verticalSpacingSmall),
        _buildTextFieldContainer(
          icon: Icons.sticky_note_2_outlined,
          labelText: "Notes (Optional)",
          controller: _notesController,
          keyboardType: TextInputType.multiline,
          maxLines: 4,
          focusNode: _notesFocusNode,
          textInputAction: TextInputAction.done,
          // Notes field အတွက် onEditingComplete ကနေ focus ကို ဖယ်ရှားခြင်း မလုပ်တော့ပါ။
          // ဘာလို့လဲဆိုတော့ ၎င်းသည် နောက်ဆုံး field ဖြစ်ပြီး အလိုအလျောက် ပိတ်သွားမှာ ဖြစ်ပါတယ်။
        ),
        const SizedBox(height: 32.0),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _onConfirmBooking,
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
            child: const Text(
              'Confirm Booking',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16.0),
      ],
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
                          const Text('More',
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
                      _buildSelectedSeatsIndicator(), // ⭐ Updated Widget Call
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
                                      child: _buildNoticeRow(
                                        icon: Icons.campaign_outlined,
                                        color: kDarkRedColor,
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
                              "Flight Class", _selectedBusClass),
                          _buildSeatStatusRow(),
                          _buildDetailRow(
                              Icons.price_change_outlined,
                              "Price per Seat",
                              '${formatCurrency.format(widget.tripInfo.price)} KS'),
                          const Divider(height: 24, thickness: 0.5),
                          _buildDetailRow(
                              Icons.monetization_on_outlined,
                              "Total Price",
                              '${formatCurrency.format(currentTotalPrice)} KS'),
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

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, color: kPrimaryColor, size: 20),
          const SizedBox(width: 12),
          Text('$label:', style: TextStyle(fontSize: 15, color: Colors.black)),
          const Spacer(),
          Text(value,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildSeatStatusRow() {
    final String label = 'Seats Selected';
    final String value = '${_chosenSeats.length} / ${widget.numberOfSeats}';
    return _buildDetailRow(Icons.event_seat_outlined, label, value);
  }

  Widget _buildTextFieldContainer({
    required IconData icon,
    required String labelText,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? errorText,
    int? maxLines = 1,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
    FocusNode? focusNode,
    TextInputAction? textInputAction,
    VoidCallback? onEditingComplete,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double iconSize = screenWidth * 0.055;

    final CrossAxisAlignment alignment = (maxLines != null && maxLines > 1)
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.center;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: errorText != null
            ? Border.all(color: Colors.red, width: 1.2)
            : null,
        boxShadow: errorText != null
            ? null
            : [
                BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 5)
              ],
      ),
      child: Row(
        crossAxisAlignment: alignment,
        children: [
          Padding(
            padding: EdgeInsets.only(
                top: (maxLines != null && maxLines > 1) ? 16.0 : 0.0,
                right: screenWidth * 0.03),
            child: Icon(icon, color: Colors.grey[700], size: iconSize),
          ),
          Expanded(
            child: TextFormField(
              focusNode: focusNode,
              textInputAction: textInputAction,
              onEditingComplete: onEditingComplete,
              controller: controller,
              keyboardType: keyboardType,
              maxLines: maxLines,
              maxLength: maxLength,
              inputFormatters: inputFormatters,
              textAlignVertical: TextAlignVertical.center,
              decoration: InputDecoration(
                labelText: errorText ?? labelText,
                counterText: "",
                labelStyle: TextStyle(
                  fontSize: screenWidth * 0.038,
                  color: errorText != null ? Colors.red : Colors.grey[600],
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                    vertical: (maxLines != null && maxLines > 1) ? 16.0 : 8.0),
                errorStyle: const TextStyle(height: 0),
              ),
              style: TextStyle(
                fontSize: screenWidth * 0.045,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              onChanged: (value) {
                setState(() {
                  if (controller == _passengerNameController) {
                    _errors['passengerName'] = null;
                  } else if (controller == _phoneNumberController) {
                    _errors['phoneNumber'] = null;
                  } else if (controller == _emailAddressController) {
                    _errors['emailAddress'] = null;
                  }
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPickerCard({
    required IconData icon,
    required String label,
    String? value,
    VoidCallback? onTap,
    String? errorText,
  }) {
    final bool hasValue = value != null && value.isNotEmpty;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    const double kHorizontalPadding = 16.0;
    const Color kWhiteColor = Colors.white;
    const Color kDarkRedColor = Colors.red;

    final double iconSize = screenWidth * 0.055;
    final double labelFontSize = screenWidth * 0.032;
    final double valueFontSize = screenWidth * 0.042;
    final double cardContentHeight = screenHeight * 0.055;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: kHorizontalPadding, vertical: 8.0),
        decoration: BoxDecoration(
          color: kWhiteColor,
          borderRadius: BorderRadius.circular(10),
          border: errorText != null
              ? Border.all(color: kDarkRedColor, width: 1.2)
              : null,
          boxShadow: errorText != null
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (hasValue && errorText == null)
                      Text(
                        label,
                        style: TextStyle(
                            fontSize: labelFontSize, color: Colors.grey[600]),
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    if (hasValue && errorText == null)
                      SizedBox(height: screenHeight * 0.003),
                    Text(
                      errorText ?? (hasValue ? value : label),
                      style: TextStyle(
                        fontSize: valueFontSize,
                        color: errorText != null
                            ? kDarkRedColor
                            : (hasValue
                                ? Colors.black87
                                : Colors.grey.shade600),
                      ),
                      softWrap: true,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ),
            Icon(Icons.arrow_drop_down,
                color: Colors.grey[700], size: iconSize),
          ],
        ),
      ),
    );
  }

  void _showGenderSelectionSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        const double dragHandleHeight = 4.0;
        const double dragHandlePadding = 16.0 * 2;
        const double titleBarHeight = 70.0;
        const double listTileHeight = 56.0;

        final double calculatedModalHeight = dragHandleHeight +
            dragHandlePadding +
            titleBarHeight +
            (_genders.length * listTileHeight) +
            _genders.length;

        final double screenHeight = MediaQuery.of(context).size.height;
        final double initialSize =
            (calculatedModalHeight / screenHeight).clamp(0.1, 0.9);

        return DraggableScrollableSheet(
          initialChildSize: initialSize,
          minChildSize: initialSize,
          maxChildSize: initialSize,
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
                        horizontal: 16.0, vertical: 15.0),
                    child: const Text(
                      'Select Gender',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: _genders.length,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        final gender = _genders[index];
                        return Column(
                          children: [
                            ListTile(
                              title: Text(gender,
                                  style: const TextStyle(fontSize: 16)),
                              onTap: () {
                                setState(() {
                                  _selectedGender = gender;
                                  _errors['gender'] = null;
                                });
                                Navigator.pop(context);
                              },
                              trailing: _selectedGender == gender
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

  void _showPassengerTypeSelectionSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        const double dragHandleHeight = 4.0;
        const double dragHandlePadding = 16.0 * 2;
        const double titleBarHeight = 70.0;
        const double listTileHeight = 56.0;

        final double calculatedModalHeight = dragHandleHeight +
            dragHandlePadding +
            titleBarHeight +
            (_passengerTypes.length * listTileHeight) +
            _passengerTypes.length;

        final double screenHeight = MediaQuery.of(context).size.height;
        final double initialSize =
            (calculatedModalHeight / screenHeight).clamp(0.1, 0.9);

        return DraggableScrollableSheet(
          initialChildSize: initialSize,
          minChildSize: initialSize,
          maxChildSize: initialSize,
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
                        horizontal: 16.0, vertical: 15.0),
                    child: const Text(
                      'Select Passenger Type',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: _passengerTypes.length,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        final type = _passengerTypes[index];
                        return Column(
                          children: [
                            ListTile(
                              title: Text(type,
                                  style: const TextStyle(fontSize: 16)),
                              onTap: () {
                                setState(() {
                                  _selectedPassengerType = type;
                                  _errors['passengerType'] = null;
                                });
                                Navigator.pop(context);
                              },
                              trailing: _selectedPassengerType == type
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

  bool _validateInputs() {
    setState(() {
      _errors.clear();
      if (_passengerNameController.text.trim().isEmpty) {
        _errors['passengerName'] = 'Passenger name is required!';
      }
      if (_phoneNumberController.text.trim().isEmpty) {
        _errors['phoneNumber'] = 'Phone number is required!';
      } else if (!RegExp(r'^(?:09)(?:\d{7}|\d{9})$')
          .hasMatch(_phoneNumberController.text.trim())) {
        _errors['phoneNumber'] = 'Enter a valid Myanmar phone number!';
      }

      if (_emailAddressController.text.trim().isNotEmpty &&
          !RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~-]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
              .hasMatch(_emailAddressController.text.trim())) {
        _errors['emailAddress'] = 'Enter a valid email address!';
      }

      if (_selectedGender == null) {
        _errors['gender'] = 'Gender is required!';
      }
      if (_selectedPassengerType == null) {
        _errors['passengerType'] = 'Passenger type is required!';
      }
    });
    return _errors.isEmpty;
  }

  void _onConfirmBooking() {
    if (_validateInputs()) {
      // TripInfo screen ကို မသွားခင်မှာ လက်ရှိ focus ရှိနေတဲ့ field ရဲ့ focus ကို ဖယ်ရှားပေးလိုက်ပါတယ်။
      // ဒါမှ TripInfo ကနေ ပြန်လာတဲ့အခါ Notes field က အလိုအလျောက် focus ပြန်မဖြစ်တော့မှာပါ။
      _notesFocusNode.unfocus();
      _phoneNumberFocusNode.unfocus();
      _passengerNameFocusNode.unfocus();
      _emailAddressFocusNode.unfocus();

      Navigator.of(context).push(MaterialPageRoute(
        builder: (context) => Info(
          tripInfo: widget.tripInfo,
          userName: _passengerNameController.text,
          userPhoneNumber: _phoneNumberController.text,
          chosenGender: _selectedGender.toString(),
          chosenPassengerType: _selectedPassengerType.toString(),
          notes: _notesController.text,
          numberOfSeats: widget.numberOfSeats,
          chosenSeats: _chosenSeats,
        ),
      ));
    }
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

  // ⭐ MODIFIED: A new premium card design as per the latest request.
  Widget _buildSelectedSeatsIndicator() {
    final List<int> chosenList = _chosenSeats.toList()..sort();

    if (chosenList.isEmpty) {
      return const SizedBox.shrink();
    }

    return _buildTitledCard(
      title: "Your Selected Seats",
      children: [
        Wrap(
          spacing: 10.0,
          runSpacing: 10.0,
          children: chosenList.map((seatNumber) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: kPrimaryColor.withOpacity(0.5),
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.event_seat,
                    color: kPrimaryColor,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$seatNumber',
                    style: TextStyle(
                      color: Colors.grey.shade800,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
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
}
