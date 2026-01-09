import 'package:flutter/material.dart';

Widget buildPickerCard({
  required IconData icon,
  required String label,
  String? value,
  VoidCallback? onTap,
  String? errorText,
  required BuildContext context,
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
                          : (hasValue ? Colors.black87 : Colors.grey.shade600),
                    ),
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
          Icon(Icons.arrow_drop_down, color: Colors.grey[700], size: iconSize),
        ],
      ),
    ),
  );
}
