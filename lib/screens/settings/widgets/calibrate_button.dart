import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CalibrateButton extends StatelessWidget {
  final String text;
  const CalibrateButton({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () {},
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF1565C0),
        side: BorderSide(color: const Color(0xFF1565C0).withOpacity(0.5)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      child: Text(text, style: GoogleFonts.lora(fontWeight: FontWeight.w600)),
    );
  }
}
