//lib/utils/helpers.dart
import 'package:flutter/material.dart';

class Helpers {
  // Format phone number for display
  static String formatPhoneNumber(String phoneNumber) {
    if (phoneNumber.length == 10 && phoneNumber.startsWith('07')) {
      return '${phoneNumber.substring(0, 3)} ${phoneNumber.substring(3, 6)} ${phoneNumber.substring(6)}';
    }
    return phoneNumber;
  }

  // Validate Sri Lankan phone number
  static bool isValidSriLankanPhoneNumber(String phoneNumber) {
    return phoneNumber.length == 10 && phoneNumber.startsWith('07');
  }

  // Show error snackbar
  static void showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Show success snackbar
  static void showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Format call duration
  static String formatCallDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '${duration.inHours > 0 ? '${duration.inHours}:$minutes' : ''}$minutes:$seconds';
  }

  // Get call status color
  static Color getCallStatusColor(String status) {
    if (status.contains('Error') || status.contains('Failed')) {
      return Colors.red;
    } else if (status.contains('Registered') || status.contains('Connected')) {
      return Colors.green;
    } else {
      return Colors.orange;
    }
  }

  // Get call status icon
  static IconData getCallStatusIcon(String status) {
    if (status.contains('Error') || status.contains('Failed')) {
      return Icons.error_outline;
    } else if (status.contains('Registered') || status.contains('Connected')) {
      return Icons.check_circle;
    } else {
      return Icons.info_outline;
    }
  }
}