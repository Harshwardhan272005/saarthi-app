
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: Color(0xFF17324D),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 15),
            Container(
              height: 95,
              width: 95,
              decoration: BoxDecoration(
                color: const Color(0xFFDDF2F2),
                borderRadius: BorderRadius.circular(50),
              ),
              child: const Icon(
                Icons.person_rounded,
                size: 55,
                color: Color(0xFF087E8B),
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'Welcome User',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFF17324D),
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Manage your healthcare profile',
              style: TextStyle(color: Color(0xFF8291A3)),
            ),
            const SizedBox(height: 30),
            _profileOption(Icons.person_outline, 'Personal Information'),
            _profileOption(Icons.medical_information_outlined, 'Medical Information'),
            _profileOption(Icons.notifications_outlined, 'Notifications'),
            _profileOption(Icons.lock_outline, 'Privacy & Security'),
            _profileOption(Icons.help_outline, 'Help & Support'),
            _profileOption(Icons.settings_outlined, 'Settings'),
            _profileOption(Icons.logout_rounded, 'Log Out'),
          ],
        ),
      ),
    );
  }

  Widget _profileOption(IconData icon, String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF087E8B)),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF17324D),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 15,
          color: Color(0xFF8291A3),
        ),
        onTap: () {},
      ),
    );
  }
}
