import 'package:flutter/material.dart';
import 'package:health_care_app/services/patient_service.dart';
import 'package:health_care_app/utils/data_utils.dart';
import 'weight_empty_screen.dart';

class SelectProfileForWeight extends StatefulWidget {
  final int userId;

  const SelectProfileForWeight({super.key, required this.userId});

  @override
  State<SelectProfileForWeight> createState() => _SelectProfileForWeightState();
}

class _SelectProfileForWeightState extends State<SelectProfileForWeight> {
  List<Map<String, dynamic>> profiles = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  Future<void> _loadProfiles() async {
    print("🔵 Load hồ sơ cân nặng cho UserID = ${widget.userId}");

    final data = await PatientService().fetchProfiles(widget.userId);

    profiles = data.map((p) {
      return {
        "FullName": getStr(p, ["FullName", "fullName"]),
        "ProfileID": getStr(p, ["ProfileID", "profileID"]),
        "Phone": getStr(p, ["Phone", "phone"]),
        "Gender": getStr(p, ["Gender", "gender"]),
        "raw": p,
      };
    }).toList();

    print("🟢 Hồ sơ nhận được (Weight):");
    for (var p in profiles) {
      print("➡️ ${p["FullName"]} - ${p["ProfileID"]}");
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    const Color primary = Color(0xFF0077B6);

    return Scaffold(
      backgroundColor: const Color(0xFFEAF4FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text("Chọn hồ sơ cân nặng", style: TextStyle(color: Colors.black)),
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
              "Chọn hồ sơ:",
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
    final bool isMale = p["Gender"].toString().toLowerCase() == "nam";

    final String fullName = p["FullName"];
    final String profileId = p["ProfileID"];
    final String phone = p["Phone"];

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WeightEmptyScreen(
              profileId: profileId,
              fullName: fullName,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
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
                    fullName.toUpperCase(),
                    style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),

                  Row(
                    children: [
                      const Icon(Icons.qr_code_2, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(profileId, style: const TextStyle(fontSize: 13)),
                      const SizedBox(width: 16),
                      const Icon(Icons.phone_android, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        phone.isEmpty ? "--" : phone,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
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
