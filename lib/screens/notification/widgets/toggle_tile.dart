import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ToggleTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color activeColor;

  const ToggleTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.activeColor = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(title,
          style: GoogleFonts.lora(fontWeight: FontWeight.w600, color: Colors.black87)),
      subtitle: Text(subtitle,
          style: GoogleFonts.lora(color: Colors.grey.shade600)),
      value: value,
      onChanged: onChanged,
      activeColor: activeColor,
    );
  }
}
