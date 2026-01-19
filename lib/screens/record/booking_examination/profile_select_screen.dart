// lib/screens/health/booking_examination/profile_select_screen.dart

import 'package:flutter/material.dart';
import 'package:health_care_app/services/booking_service.dart';

class ProfileSelectScreen extends StatefulWidget {
  final int userId;

  const ProfileSelectScreen({super.key, required this.userId});

  @override
  State<ProfileSelectScreen> createState() => _ProfileSelectScreenState();
}

class _ProfileSelectScreenState extends State<ProfileSelectScreen> {
  final BookingService _service = BookingService();

  List<dynamic> profiles = [];
  bool loading = true;

  final Color umcBlue = const Color(0xFF0076FF);

  @override
  void initState() {
    super.initState();
    loadProfiles();
  }

  Future<void> loadProfiles() async {
    profiles = await _service.getProfiles(widget.userId);

    print("📌 Profiles Loaded: $profiles");

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.4,
        centerTitle: true,
        iconTheme: IconThemeData(color: umcBlue),
        title: Text(
          "Chọn hồ sơ",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: umcBlue,
          ),
        ),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          const SizedBox(height: 8),

          // Tất cả hồ sơ
          _profileTile(
            title: "Tất cả hồ sơ",
            subtitle: "Xem tất cả phiếu khám",
            icon: Icons.group,
            onTap: () => Navigator.pop(context, "all"),
          ),

          const Divider(height: 1),

          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: profiles.length,
              itemBuilder: (_, i) {
                final p = profiles[i];
                return _profileTile(
                  title: p["fullName"],
                  subtitle: "Mã hồ sơ: ${p["profileID"]}",
                  icon: Icons.person,
                  onTap: () => Navigator.pop(context, p["profileID"]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Function() onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: CircleAvatar(
        radius: 22,
        backgroundColor: const Color(0xFFE8F2FF),
        child: Icon(icon, color: umcBlue, size: 22),
      ),
      title: Text(title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.black54)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
