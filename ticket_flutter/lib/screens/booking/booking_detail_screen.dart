import 'dart:io';
import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:ticket_flutter/screens/booking/booking_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';

// Info and _TripInfoState widgets do not need changes.
class BookingInfo extends StatefulWidget {
  final BusTicket ticket;

  const BookingInfo({
    super.key,
    required this.ticket,
  });

  @override
  State<BookingInfo> createState() => _TripBookingInfoState();
}

class _TripBookingInfoState extends State<BookingInfo> {
  @override
  Widget build(BuildContext context) {
    return BusTicketScreen(
      ticket: widget.ticket,
    );
  }
}

// --- ပြင်ဆင်ပြီးသား BusTicketScreen (PDF ဒီဇိုင်းအသစ်ပါဝင်) ---
class BusTicketScreen extends StatelessWidget {
  final BusTicket ticket;

  const BusTicketScreen({
    super.key,
    required this.ticket,
  });

  // --- Functions: လက်မှတ်ကို PDF အဖြစ် Download လုပ်သည် ---
  Future<void> _downloadTicket(BuildContext context) async {
    // Permission တောင်းခံခြင်း
    var status = await Permission.storage.request();
    // Android 13 နဲ့အထက်အတွက်
    if (Platform.isAndroid &&
        (await Permission.photos.request()).isGranted &&
        (await Permission.videos.request()).isGranted) {
      status = PermissionStatus.granted;
    }

    if (status.isGranted) {
      try {
        // PDF ဖန်တီးခြင်း
        final pdf = pw.Document();

        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a3,
            build: (pw.Context pdfContext) {
              return pw.Padding(
                padding: const pw.EdgeInsets.symmetric(
                    horizontal: 24.0, vertical: 30.0),
                child: pw.Container(
                  decoration: pw.BoxDecoration(
                    borderRadius: pw.BorderRadius.circular(12),
                    border: pw.Border.all(color: PdfColors.grey300),
                    color: PdfColors.grey100,
                  ),
                  padding: const pw.EdgeInsets.all(24),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      _buildPdfHeader(ticket: ticket),
                      pw.SizedBox(height: 10),
                      _buildPdfTitledCard(title: "Ticket Id", children: [
                        _buildPdfInfoRow("Ticket Id", ticket.ticketid),
                      ]),
                      pw.SizedBox(height: 24),
                      _buildPdfTitledCard(title: "Route Details", children: [
                        _buildPdfInfoRow(
                            "Origin", ticket.tripInfo.startLocation),
                        _buildPdfInfoRow(
                            "Destination", ticket.tripInfo.endLocation),
                      ]),
                      pw.SizedBox(height: 24),
                      _buildPdfTitledCard(
                        title: "Passenger Details",
                        children: [
                          _buildPdfInfoRow("Full Name", ticket.userName),
                          _buildPdfInfoRow(
                              "Phone Number", ticket.userPhoneNumber),
                          _buildPdfInfoRow("Gender", ticket.chosenGender),
                          _buildPdfInfoRow(
                              "Passenger Type", ticket.chosenPassengerType),
                        ],
                      ),
                      pw.SizedBox(height: 24),
                      _buildPdfTitledCard(
                        title: "Booking Details",
                        children: [
                          _buildPdfInfoRow(
                              "Departure Date", ticket.tripInfo.departureDate),
                          _buildPdfInfoRow(
                            "Departure Time",
                            DateFormat("h:mm a").format(
                              DateFormat("HH:mm:ss")
                                  .parse(ticket.tripInfo.startTime),
                            ),
                          ),
                          _buildPdfInfoRow(
                              "Arrival Date", ticket.tripInfo.arrivalDate),
                          _buildPdfInfoRow(
                            "Arrival Time",
                            DateFormat("h:mm a").format(
                              DateFormat("HH:mm:ss")
                                  .parse(ticket.tripInfo.endTime),
                            ),
                          ),
                          _buildPdfInfoRow(
                              "Seat Number", ticket.chosenSeats.join(', ')),
                          _buildPdfInfoRow(
                            "Total Seats",
                            '${ticket.numberOfSeats} ${ticket.numberOfSeats == 1 ? "Seat" : "Seats"}',
                          ),
                          if (ticket.notes.isNotEmpty)
                            _buildPdfInfoRow("Notes", ticket.notes),
                        ],
                      ),
                      pw.SizedBox(height: 24),
                      _buildPdfTitledCard(
                        title: "Amount Kyat",
                        children: [
                          _buildPdfInfoRow(
                              "Amount ", "${ticket.totalPrice}MMK"),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );

        // --- ပြင်ဆင်ပြီးသား အပိုင်း: Downloads Folder ကိုသုံးခြင်း ---
        final downloadsDirectory = await getDownloadsDirectory();
        if (downloadsDirectory != null) {
          final path =
              '${downloadsDirectory.path}/BusTicket_${ticket.userName.replaceAll(' ', '_')}.pdf';
          final file = File(path);

          await file.writeAsBytes(await pdf.save());

          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content:
                    Text('လက်မှတ်ကို PDF အဖြစ် သိမ်းဆည်းလိုက်ပါပြီ: $path'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Downloads directory ကို ရှာမတွေ့ပါ'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Download လုပ်ရာတွင် အမှားဖြစ်ပွားခဲ့ပါသည်: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permission denied to access storage'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  // --- PDF ဖန်တီးရန်အတွက် Helper widgets များ ---

  // PDF ခေါင်းစီး
  pw.Widget _buildPdfHeader({required BusTicket ticket}) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: [
            pw.Text(
              ' ',
              style: pw.TextStyle(
                fontSize: 30,
              ),
            ),
            pw.Text(
              'Flight Ticket',
              style: pw.TextStyle(
                fontSize: 30,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blueGrey900,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 10),
      ],
    );
  }

  // ခေါင်းစဉ်ပါသည့် ကတ်ဒီဇိုင်းအသစ်
  pw.Widget _buildPdfTitledCard(
      {required String title, required List<pw.Widget> children}) {
    return pw.Container(
      padding: pw.EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(12),
        border: pw.Border.all(color: PdfColors.grey300),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title,
              style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blueGrey800)),
          pw.Divider(height: 16, thickness: 0.5, color: PdfColors.grey400),
          ...children,
        ],
      ),
    );
  }

  // အသေးစိတ်အချက်အလက်ပြသည့် တန်းစီဒီဇိုင်းအသစ်
  pw.Widget _buildPdfInfoRow(String label, String? value) {
    return pw.Padding(
      padding: pw.EdgeInsets.symmetric(vertical: 6.0),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              style: pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
          pw.Text(value ?? 'N/A',
              style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 15,
                  color: PdfColors.blueGrey900)),
        ],
      ),
    );
  }

  // သတိပေးချက်ကို ပိုကောင်းအောင်ပြုလုပ်ထားသည့် ဒီဇိုင်း

  // --- Standard Flutter UI Widgets (မူလအတိုင်း) ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Booking Details',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: kPrimaryColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
            onPressed: () => _downloadTicket(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitledCard(
              title: "Important Notices",
              children: ticket.tripInfo.notice.isEmpty
                  ? [
                      const Text("No special notices for this trip.",
                          style: TextStyle(color: kDarkRedColor))
                    ]
                  : ticket.tripInfo.notice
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
            _buildTitledCard(title: "Ticket ID", children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    Icon(Icons.confirmation_num,
                        color: kPrimaryColor, size: 20),
                    const SizedBox(width: 16),
                    Text("Ticket Id",
                        style: TextStyle(color: Colors.black, fontSize: 14)),
                    const Spacer(),
                    Text(ticket.ticketid,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15)),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 24),
            _buildTitledCard(title: "Flight Details", children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    Icon(Icons.flight_sharp, color: kPrimaryColor, size: 20),
                    const SizedBox(width: 16),
                    Text("Air Line",
                        style: TextStyle(color: Colors.black, fontSize: 14)),
                    const Spacer(),
                    Text(ticket.tripInfo.busName,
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
                    Text(ticket.tripInfo.busNumber,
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
                    _buildClassChip(ticket.tripInfo.classType),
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
                  children: ticket.tripInfo.services
                      .map((service) => _buildServiceChip(service))
                      .toList(),
                )
              ],
            ),
            const SizedBox(height: 24),
            _buildTitledCard(
              title: "Route Detail",
              children: [
                _buildInfoRow(Icons.my_location_outlined, "Origin",
                    ticket.tripInfo.startLocation),
                _buildInfoRow(Icons.location_on_outlined, "Destination",
                    ticket.tripInfo.endLocation),
              ],
            ),
            const SizedBox(height: 24),
            _buildTitledCard(
              title: "Passenger Details",
              children: [
                _buildInfoRow(
                    Icons.person_outline, "Full Name", ticket.userName),
                _buildInfoRow(Icons.phone_outlined, "Phone Number",
                    ticket.userPhoneNumber),
                _buildInfoRow(Icons.wc, "Gender", ticket.chosenGender),
                _buildInfoRow(Icons.people_outline, "Passenger Type",
                    ticket.chosenPassengerType),
              ],
            ),
            const SizedBox(height: 24),
            _buildTitledCard(
              title: "Booking Details",
              children: [
                _buildInfoRow(Icons.calendar_today_outlined, "Departure Date",
                    ticket.tripInfo.departureDate),
                _buildInfoRow(
                  Icons.access_time,
                  "Departure Time",
                  DateFormat("h:mm a").format(
                    DateFormat("HH:mm:ss").parse(ticket.tripInfo.startTime),
                  ),
                ),
                _buildInfoRow(Icons.calendar_today_outlined, "Arrival Date",
                    ticket.tripInfo.arrivalDate),
                _buildInfoRow(
                    Icons.payment, "Amount Kyats", "${ticket.totalPrice} MMK"),
                _buildInfoRow(
                  Icons.access_time,
                  "Arrival Time",
                  DateFormat("h:mm a").format(
                    DateFormat("HH:mm:ss").parse(ticket.tripInfo.endTime),
                  ),
                ),
                _buildInfoRow(Icons.event_seat_outlined, "Seat Number",
                    ticket.chosenSeats.join(', ')),
                _buildInfoRow(
                  Icons.confirmation_number_outlined,
                  "Total Seats",
                  '${ticket.numberOfSeats} ${ticket.numberOfSeats == 1 ? "Seat" : "Seats"}',
                ),
                if (ticket.notes.isNotEmpty)
                  _buildInfoRow(Icons.notes_outlined, "Notes", ticket.notes,
                      isNote: true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildTitledCard(
      {required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(0, 0, 255, 0.05),
        borderRadius: BorderRadius.circular(16),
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

  Widget _buildInfoRow(IconData icon, String label, String value,
      {bool isNote = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment:
            isNote ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Icon(icon, color: kPrimaryColor, size: 20),
          const SizedBox(width: 16),
          Text(label, style: TextStyle(color: Colors.black, fontSize: 14)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                fontStyle: isNote ? FontStyle.italic : FontStyle.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildStopsRow({required List<String> stops}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.alt_route_outlined, color: Colors.grey.shade500, size: 20),
          const SizedBox(width: 16),
          Text("Stops",
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
          const SizedBox(width: 10),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 6.0,
              runSpacing: 6.0,
              children: stops
                  .map((stop) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8.0, vertical: 4.0),
                        decoration: BoxDecoration(
                          color: kPrimaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Text(
                          stop,
                          style: const TextStyle(
                            color: kPrimaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ))
                  .toList(),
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

  Widget _buildClassChip(String busClass) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
          border: Border.all(color: Colors.amber.shade700),
          borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star, color: Colors.amber.shade700, size: 14),
          const SizedBox(width: 4),
          Text(busClass,
              style: TextStyle(
                  color: Colors.amber.shade800,
                  fontWeight: FontWeight.bold,
                  fontSize: 12)),
        ],
      ),
    );
  }
}
