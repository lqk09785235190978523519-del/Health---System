// lib/screens/booking/select_profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/patient_service.dart';
import '../../utils/data_utils.dart';
import 'create_profile_screen.dart';
import 'specialty_list_screen.dart';

class SelectProfileScreen extends StatefulWidget {
  const SelectProfileScreen({super.key});
  @override
  State<SelectProfileScreen> createState() => _SelectProfileScreenState();
}

class _SelectProfileScreenState extends State<SelectProfileScreen> {
  List<Map<String, dynamic>> profiles = [];
  bool loading = true;
  int? selectedIndex;

  @override
  void initState() {
    super.initState();
    loadProfiles();
  }

  Future<void> loadProfiles() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    final userId = getInt(auth.user, ["UserID", "userID"]);
    print("🔵 SELECT PROFILE — USERID: $userId");

    final data = await PatientService().fetchProfiles(userId ?? 0);

    setState(() {
      profiles = List<Map<String, dynamic>>.from(data);
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF0077B6);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          "Đặt khám",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          _stepProgress(),
          const SizedBox(height: 16),
          const Text(
            "Chọn hồ sơ đặt khám",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _horizontalProfileIcons(primary),
          const Divider(height: 30, thickness: 1),
          Expanded(child: _profileList()),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP PROGRESS
  // ---------------------------------------------------------------------------
  Widget _stepProgress() {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _stepIcon(Icons.person, true),
          _stepLine(),
          _stepIcon(Icons.medical_information_outlined, false),
          _stepLine(),
          _stepIcon(Icons.list_alt_rounded, false),
          _stepLine(),
          _stepIcon(Icons.wallet, false),
          _stepLine(),
          _stepIcon(Icons.receipt_long, false),
        ],
      ),
    );
  }

  Widget _stepIcon(IconData icon, bool active) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: active ? Colors.blue.shade100 : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: active ? Colors.blue : Colors.grey),
    );
  }

  Widget _stepLine() => Container(width: 18, height: 3, color: Colors.grey.shade400);

  // ---------------------------------------------------------------------------
  // HORIZONTAL PROFILE SHORTCUTS
  // ---------------------------------------------------------------------------
  Widget _horizontalProfileIcons(Color primary) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final userId = getInt(auth.user, ["UserID", "userID"]);

    return SizedBox(
      height: 120,
      child: Row(
        children: [
          const SizedBox(width: 16),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CreateProfileScreen()),
            ).then((_) => loadProfiles()),
            child: _circleItem(
              label: "Thêm mới",
              avatar: Icons.add,
              isAdd: true,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: 16),
              itemCount: profiles.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) {
                final item = profiles[i];

                final fullName = getStr(item, ["FullName", "fullName"]);
                final profileId = getStr(item, ["ProfileID", "profileID"]);
                final gender = getStr(item, ["Gender", "gender"]);

                return GestureDetector(
                  onTap: () {
                    profiles[i]["UserID"] = userId; // ⬅ IMPORTANT FIX

                    setState(() => selectedIndex = i);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SpecialtyListScreen(profile: profiles[i]),
                      ),
                    );
                  },
                  child: _circleItem(
                    label: fullName.split(" ").last,
                    subLabel: profileId,
                    avatar: gender == "Nữ"
                        ? "assets/images/avaFemale.png"
                        : "assets/images/avaMale.png",
                    isSelected: selectedIndex == i,
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }

  Widget _circleItem({
    required dynamic avatar,
    String? label,
    String? subLabel,
    bool isSelected = false,
    bool isAdd = false,
  }) {
    const primary = Color(0xFF0077B6);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? primary : Colors.transparent,
              width: 3,
            ),
          ),
          child: CircleAvatar(
            radius: 30,
            backgroundColor: Colors.blue.shade50,
            child: isAdd
                ? const Icon(Icons.add, color: primary, size: 32)
                : ClipOval(
              child: Image.asset(
                avatar,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        if (label != null) Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        if (subLabel != null) Text(subLabel, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // LIST OF PROFILES
  // ---------------------------------------------------------------------------
  Widget _profileList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: profiles.length,
      itemBuilder: (_, i) => _profileCard(profiles[i]),
    );
  }

  Widget _profileCard(Map profile) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final userId = getInt(auth.user, ["UserID", "userID"]);

    final fullName = getStr(profile, ["FullName", "fullName"]);
    final profileId = getStr(profile, ["ProfileID", "profileID"]);
    final phone = getStr(profile, ["Phone", "phone"]);

    return GestureDetector(
      onTap: () {
        profile["UserID"] = userId; // ⬅ FIX QUAN TRỌNG

        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SpecialtyListScreen(profile: profile)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.blue.shade50,
              child: const Icon(Icons.info, color: Color(0xFF0077B6)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(fullName, style: const TextStyle(color: Color(0xFF0077B6), fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.qr_code, size: 16),
                    const SizedBox(width: 6),
                    Text(profileId),
                  ]),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.phone_android, size: 16),
                    const SizedBox(width: 6),
                    Text(phone),
                  ]),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }
}
