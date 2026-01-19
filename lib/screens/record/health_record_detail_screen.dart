// lib/screens/health/health_record_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:health_care_app/utils/data_utils.dart';
import 'health_profile_info_screen.dart';
import 'health_record_view_screen.dart';
import 'booking_examination/examination_form.dart';

class HealthRecordDetailScreen extends StatelessWidget {
  final Map<String, dynamic> profile;

  const HealthRecordDetailScreen({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    const Color primary = Color(0xFF0077B6);

    print("🔵 OPEN HealthRecordDetailScreen → PROFILE = $profile");

    final menu = [
      {"icon": Icons.person_outline, "label": "THÔNG TIN HỒ SƠ"},
      {"icon": Icons.folder_shared, "label": "XEM HỒ SƠ SỨC KHỎE"},
      {"icon": Icons.receipt_long, "label": "PHIẾU ĐĂNG KÝ KHÁM"},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFE7F1FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.4,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text(
          getStr(profile, ["fullName"], def: "Hồ sơ"),
          style: const TextStyle(color: Colors.black),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: menu.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: primary.withOpacity(0.1),
                  child: Icon(item["icon"] as IconData, color: primary),
                ),
                title: Text(
                  item["label"] as String,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  switch (item["label"]) {
                    case "THÔNG TIN HỒ SƠ":
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              HealthProfileInfoScreen(profile: profile),
                        ),
                      );

                      break;

                    case "XEM HỒ SƠ SỨC KHỎE":
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HealthRecordViewScreen(
                            profileId: getStr(profile, ["profileID"]),
                            fullName: getStr(profile, ["fullName"]),
                          ),
                        ),
                      );
                      break;

                    case "PHIẾU ĐĂNG KÝ KHÁM":
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ExaminationForm(
                            userId: getInt(profile, ["userID"])!,
                            profileId: getStr(profile, ["profileID"]),
                            fullName: getStr(profile, ["fullName"]),
                          ),
                        ),
                      );
                      break;
                  }
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
