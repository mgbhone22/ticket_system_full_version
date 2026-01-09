import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:flutter/material.dart';

// Example Purple Color

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('FAQ & Help'),
        foregroundColor: Colors.white,
        elevation: 0,
        // Using a consistent gradient for a premium look
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [kPrimaryColor, kPrimaryColor.withOpacity(0.8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Booking Section ---
            _buildSectionHeader(
              context,
              'Booking',
              Icons.confirmation_number_rounded,
            ),
            _buildFaqTile(
              question: 'How do I book a ticket?',
              answer:
                  '1. On the home screen, select your departure and destination points, and choose a date.\n'
                  '2. Browse the available bus trips and select your preferred one.\n'
                  '3. Choose your seat and proceed to fill in passenger details.\n'
                  '4. Complete the payment to confirm your booking.',
            ),
            _buildFaqTile(
              question: 'Can I book a ticket for someone else?',
              answer:
                  'Yes, you can. During the booking process, simply enter the details (name, NRC/Passport, phone number) of the person who will be traveling.',
            ),
            _buildFaqTile(
              question: 'How do I know my booking is confirmed?',
              answer:
                  'Once your payment is successful, you will receive a confirmation SMS and your e-ticket will be available in the "My Bookings" section of the app.',
            ),
            const SizedBox(height: 16),
            const Divider(indent: 20, endIndent: 20),

            // --- Payment Section ---
            _buildSectionHeader(context, 'Payment', Icons.payment_rounded),
            _buildFaqTile(
              question: 'What payment methods do you accept?',
              answer:
                  'We accept various payment methods including KBZPay, WavePay, AYA Pay, and other mobile banking apps. We also support MPU debit/credit cards.',
            ),
            _buildFaqTile(
              question: 'Is my payment secure?',
              answer:
                  'Absolutely. All payments are processed through secure, encrypted gateways to protect your financial information.',
            ),
            _buildFaqTile(
              question:
                  'My payment failed, but the amount was deducted from my account. What should I do?',
              answer:
                  'This usually happens due to a network issue. The deducted amount will be automatically refunded to your account within 24 hours. If not, please contact our customer support with your transaction details.',
            ),
            const SizedBox(height: 16),
            const Divider(indent: 20, endIndent: 20),

            // --- Cancellation Section ---
            _buildSectionHeader(
                context, 'Cancellation & Refunds', Icons.cancel_rounded),
            _buildFaqTile(
              question: 'How can I cancel my ticket?',
              answer:
                  'Go to the "My Bookings" section, select the ticket you wish to cancel, and tap the "Cancel Booking" button. Please note that cancellations are subject to the bus operator\'s policy.',
            ),
            _buildFaqTile(
              question: 'Is there a cancellation fee?',
              answer:
                  'Yes, a cancellation fee usually applies. The fee amount depends on the bus operator\'s policy and how far in advance you cancel the ticket. The refundable amount will be shown before you confirm the cancellation.',
            ),
            _buildFaqTile(
              question: 'When will I receive my refund?',
              answer:
                  'After cancellation, the refund will be processed to your original payment account within 3 to 5 business days.',
            ),
            _buildFaqTile(
              question: 'Can I cancel my ticket just before departure?',
              answer:
                  'Most bus operators do not allow cancellations within 3 to 6 hours of the departure time. Please check the cancellation policy mentioned on your ticket.',
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget for section headers with an icon
  Widget _buildSectionHeader(
      BuildContext context, String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 8.0),
      child: Row(
        children: [
          Icon(icon, color: kPrimaryColor, size: 24),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
          ),
        ],
      ),
    );
  }

  // Helper widget for a collapsible FAQ tile
  Widget _buildFaqTile({required String question, required String answer}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: Card(
        elevation: 0.5,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ExpansionTile(
          shape: const Border(), // Removes border when expanded
          iconColor: kPrimaryColor,
          collapsedIconColor: Colors.grey[700],
          title: Text(
            question,
            style: const TextStyle(
                fontWeight: FontWeight.w500, color: Colors.black87),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Text(
                answer,
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                  height: 1.5, // Improves readability
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
