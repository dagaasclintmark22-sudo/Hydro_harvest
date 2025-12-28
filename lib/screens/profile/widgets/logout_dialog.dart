import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/profile_colors.dart';
import 'package:hydro_harvest/screens/login_page.dart';

class LogoutDialog {
  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: ProfileColors.pageBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Log Out',
            style: GoogleFonts.lora(
              fontWeight: FontWeight.bold,
              color: ProfileColors.primaryTextBlue,
            ),
          ),
          content: Text(
            'Are you sure you want to log out?',
            style: GoogleFonts.lora(
              color: ProfileColors.secondaryText,
              fontSize: 16,
            ),
          ),
          actions: [
            TextButton(
              child: Text(
                'Cancel',
                style: GoogleFonts.lora(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade700,
                ),
              ),
              onPressed: () => Navigator.pop(dialogContext),
            ),
            TextButton(
              child: Text(
                'Log Out',
                style: GoogleFonts.lora(
                  fontWeight: FontWeight.bold,
                  color: ProfileColors.logoutRed,
                ),
              ),
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                  (route) => false,
                );
              },
            ),
          ],
        );
      },
    );
  }
}
