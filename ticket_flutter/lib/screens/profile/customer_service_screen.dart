import 'package:ticket_flutter/constants/colors/color_constants.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomerServiceScreenV5 extends StatelessWidget {
  const CustomerServiceScreenV5({super.key});

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $urlString');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Customer Service'),
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [kPrimaryColor.withOpacity(0.9), kPrimaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Header Section ---
              const SizedBox(height: 24),
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 45,
                      backgroundColor: kPrimaryColor.withOpacity(0.1),
                      child: const Icon(Icons.support_agent_rounded,
                          size: 50, color: kPrimaryColor),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'How Can We Help?',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                    ),
                    const SizedBox(height: 8),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.0),
                      child: Text(
                        'Our customer service team is ready to assist you. Please choose an option below.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // --- Direct Contact Section ---
              _buildSectionHeader(context, 'Get in Touch'),
              _buildContactCard(
                icon: Icons.call_rounded,
                iconColor: Colors.green,
                title: 'Call Center',
                subtitle: 'Available 24/7 for instant help',
                onTap: () => _launchUrl('tel:+959681771378'),
              ),
              _buildContactCard(
                icon: Icons.email_rounded,
                iconColor: Colors.orange,
                title: 'Email Support',
                subtitle: 'We will get back to you within 24 hours',
                onTap: () => _launchUrl(
                    'mailto:mgbhone556@gmail.com?subject=Support Request'),
              ),
              const SizedBox(height: 24),
              const Divider(height: 1, indent: 24, endIndent: 24),
              const SizedBox(height: 24),

              // --- Social Media Section ---
              _buildSectionHeader(context, 'Follow Us'),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildSocialIcon(
                      icon: Icons.facebook,
                      color: const Color(0xFF1877F2),
                      label: 'Facebook',
                      onPressed: () =>
                          _launchUrl('https://www.facebook.com/yourpage'),
                    ),
                    _buildSocialIcon(
                      icon: Icons.tiktok,
                      color: Colors.black,
                      label: 'TikTok',
                      onPressed: () =>
                          _launchUrl('https://tiktok.com/@yourprofile'),
                    ),
                    _buildSocialIcon(
                      icon: Icons.telegram,
                      color: const Color(0xFF2AABEE),
                      label: 'Telegram',
                      onPressed: () => _launchUrl('https://t.me/yourchannel'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // --- FAQ Section ---
              _buildSectionHeader(context, 'Frequently Asked Questions'),
              _buildFaqTile(
                question: 'How do I cancel my ticket?',
                answer:
                    'You can cancel your ticket from the "My Bookings" section up to 3 hours before departure. A cancellation fee may apply.',
              ),
              _buildFaqTile(
                question: 'Can I change my seat?',
                answer:
                    'Unfortunately, seat changes are not permitted after a booking is confirmed. Please cancel and re-book if you wish to change your seat.',
              ),
              _buildFaqTile(
                question: 'What if I miss my flight?',
                answer:
                    'If you miss your flight, the ticket is considered non-refundable. We recommend arriving at the boarding point at least 30 minutes early.',
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 12.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.black.withOpacity(0.85),
            ),
      ),
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        elevation: 4,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: iconColor.withOpacity(0.1),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.grey[400],
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFaqTile({required String question, required String answer}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        iconColor: kPrimaryColor,
        collapsedIconColor: Colors.grey[600],
        title: Text(
          question,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 15,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              answer,
              style:
                  TextStyle(color: Colors.grey[700], height: 1.5, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialIcon({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(50),
          child: Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.1),
              border: Border.all(color: color.withOpacity(0.3), width: 1.5),
            ),
            child: Icon(icon, color: color, size: 30),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Colors.black54),
        ),
      ],
    );
  }
}
