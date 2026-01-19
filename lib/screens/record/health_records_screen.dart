// lib/screens/health/health_records_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health_care_app/providers/auth_provider.dart';
import 'package:health_care_app/services/patient_service.dart';
import 'package:health_care_app/utils/data_utils.dart';
import 'health_record_detail_screen.dart';

class HealthRecordsScreen extends StatefulWidget {
  const HealthRecordsScreen({super.key});

  @override
  State<HealthRecordsScreen> createState() => _HealthRecordsScreenState();
}

class _HealthRecordsScreenState extends State<HealthRecordsScreen> {
  List<Map<String, dynamic>> profiles = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  Future<void> _loadProfiles() async {
    final user = Provider.of<AuthProvider>(context, listen: false).user;

    final userId = user?["userID"] ?? user?["UserID"];
    if (userId == null) return;

    final data = await PatientService().fetchProfiles(userId);

    profiles = data.map((p) {
      return {
        "FullName": getStr(p, ["fullName", "FullName"]),
        "ProfileID": getStr(p, ["profileID", "ProfileID"]),
        "Phone": getStr(p, ["phone", "Phone"]),
        "Gender": getStr(p, ["gender", "Gender"]),
        "BirthDate": getStr(p, ["birthDate", "BirthDate"]),
        "Address": getStr(p, ["address", "Address"]),
        "Email": getStr(p, ["email", "Email"]),
        "raw": p,
      };
    }).toList();

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final Color primary = const Color(0xFF0077B6);

    return Scaffold(
      backgroundColor: const Color(0xFFEAF4FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text("Hồ sơ sức khỏe", style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Chọn hồ sơ sức khỏe:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: profiles.length,
                itemBuilder: (_, i) =>
                    _buildProfileCard(context, profiles[i], primary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(
      BuildContext context, Map<String, dynamic> p, Color primary) {
    final isMale =
        getStr(p, ["Gender", "gender"]).toLowerCase() == "nam";

    return GestureDetector(
      onTap: () async {
        final res = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => HealthRecordDetailScreen(profile: p["raw"]),
          ),
        );

        if (res is Map && res["deleted"] == true) {
          setState(() {
            profiles.removeWhere((x) => x["ProfileID"] == p["ProfileID"]);
          });
        } else if (res is Map && res["updated"] == true) {
          await _loadProfiles();
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: primary.withOpacity(0.1),
              backgroundImage: AssetImage(
                isMale
                    ? "assets/images/avaMale.png"
                    : "assets/images/avaFemale.png",
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    getStr(p, ["FullName", "fullName"]).toUpperCase(),
                    style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.qr_code_2, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(getStr(p, ["ProfileID", "profileID"], def: "--"),
                          style: const TextStyle(fontSize: 13)),
                      const SizedBox(width: 16),
                      const Icon(Icons.phone_android,
                          size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(getStr(p, ["Phone", "phone"], def: "--"),
                          style: const TextStyle(fontSize: 13)),
                    ],
                  )
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
