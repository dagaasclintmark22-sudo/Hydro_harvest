import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'widgets/profile_menu_option.dart';
import 'widgets/logout_dialog.dart';
import 'constants/profile_colors.dart';
import 'package:hydro_harvest/screens/account/account_info_page.dart';
import 'package:hydro_harvest/screens/notification/notification_page.dart';
import 'package:hydro_harvest/screens/security/security_page.dart';
import 'package:hydro_harvest/screens/help/help_page.dart';
import 'package:hydro_harvest/services/auth_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileColors.pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: ProfileColors.primaryTextBlue),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.edit, color: ProfileColors.primaryTextBlue),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const AccountInformationPage()),
              ).then((_) => setState(() {})); // Refresh on return
            },
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _authService.getCurrentUserData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final userData = snapshot.data;
          final fullName = userData?['fullName'] ?? 'User';
          final email = userData?['email'] ?? 'No Email';
          final photoUrl = userData?['photoUrl'];

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey[200],
                    backgroundImage: photoUrl != null
                        ? (photoUrl.startsWith('http') 
                            ? NetworkImage(photoUrl) 
                            : MemoryImage(base64Decode(photoUrl.split(',').last)) as ImageProvider)
                        : null,
                    child: photoUrl == null 
                        ? const Icon(Icons.person, size: 60, color: Colors.grey)
                        : null,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    fullName,
                    style: GoogleFonts.lora(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: ProfileColors.primaryTextBlue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: GoogleFonts.lora(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: ProfileColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 40),
                  ProfileMenuOption(
                    icon: Icons.person_outline,
                    title: 'Account Information',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const AccountInformationPage()),
                      ).then((_) => setState(() {})); // Refresh on return
                    },
                  ),
                  const SizedBox(height: 16),
                  ProfileMenuOption(
                    icon: Icons.notifications_none,
                    title: 'Notification',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const NotificationPage()),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  ProfileMenuOption(
                    icon: Icons.lock_outline,
                    title: 'Security',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SecurityPage()),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  ProfileMenuOption(
                    icon: Icons.help_outline,
                    title: 'Help & About',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const HelpPage()),
                      );
                    },
                  ),
                  const SizedBox(height: 40),
                  GestureDetector(
                    onTap: () => LogoutDialog.show(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: ProfileColors.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Center(
                        child: Text(
                          'Log Out',
                          style: GoogleFonts.lora(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: ProfileColors.logoutRed,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
