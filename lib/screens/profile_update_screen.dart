import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../utils/data_utils.dart';
import '../utils/format_utils.dart';
import '../config/api_config.dart';

class ProfileUpdateScreen extends StatefulWidget {
  const ProfileUpdateScreen({super.key});

  @override
  State<ProfileUpdateScreen> createState() => _ProfileUpdateScreenState();
}

class _ProfileUpdateScreenState extends State<ProfileUpdateScreen> {
  late TextEditingController fullNameCtrl;
  late TextEditingController phoneCtrl;
  late TextEditingController emailCtrl;
  late TextEditingController birthCtrl;

  String gender = "Nam";
  DateTime? birthDate;
  File? newAvatar;
  final picker = ImagePicker();
  bool loading = false;

  final Color primary = const Color(0xFF008CFF);

  @override
  void initState() {
    super.initState();

    final user = Provider.of<AuthProvider>(context, listen: false).user ?? {};

    fullNameCtrl =
        TextEditingController(text: getStr(user, ["FullName", "fullName"]));
    phoneCtrl =
        TextEditingController(text: getStr(user, ["Phone", "phone"]));
    emailCtrl =
        TextEditingController(text: getStr(user, ["Email", "email"]));

    gender = getStr(user, ["Gender", "gender"], def: "Nam");

    String rawBirth = getStr(user, ["BirthDate", "birthDate"]);
    birthDate = rawBirth.isNotEmpty ? DateTime.tryParse(rawBirth) : null;

    birthCtrl = TextEditingController(
      text: birthDate != null ? formatDate(birthDate) : "",
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user ?? {};

    final maskedPhone = getMaskedPhone(getStr(user, ["Phone", "phone"]));
    final avatar = getStr(user, ["Avatar", "avatar"]);

    // ==========================
    // 🔵 Avatar hiển thị đúng từ server
    // ==========================
    ImageProvider avatarImg;

    if (newAvatar != null) {
      avatarImg = FileImage(newAvatar!);
    } else if (avatar != null && avatar.isNotEmpty) {
      avatarImg = NetworkImage("${ApiConfig.avatarBaseUrl}/$avatar");
    } else {
      avatarImg = AssetImage(
          gender == "Nữ" ? "assets/images/avaFemale.png" : "assets/images/avaMale.png");
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F9),
      appBar: AppBar(
        title: const Text(
          "Thông tin cá nhân",
          style: TextStyle(
              fontWeight: FontWeight.bold, color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              GestureDetector(
                onTap: pickNewAvatar,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey.shade300,
                      backgroundImage: avatarImg,
                    ),
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: primary,
                      child: const Icon(Icons.camera_alt,
                          color: Colors.white),
                    )
                  ],
                ),
              ),

              const SizedBox(height: 8),
              Text(maskedPhone,
                  style: TextStyle(color: Colors.grey.shade600)),

              const SizedBox(height: 30),

              inputLabel("Số điện thoại"),
              textBox(phoneCtrl, readOnly: true, icon: Icons.lock),

              inputLabel("Họ và tên"),
              textBox(fullNameCtrl, icon: Icons.person),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        inputLabel("Ngày sinh"),
                        GestureDetector(
                          onTap: pickBirthDate,
                          child: AbsorbPointer(
                            child: textBox(birthCtrl,
                                icon: Icons.calendar_today),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        inputLabel("Giới tính"),
                        genderDropdown(),
                      ],
                    ),
                  ),
                ],
              ),

              inputLabel("Email"),
              textBox(emailCtrl, icon: Icons.email),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: loading ? null : updateUserInfo,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: loading
                      ? const CircularProgressIndicator(
                      color: Colors.white)
                      : const Text(
                    "Cập nhật thông tin",
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget inputLabel(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      t,
      style: const TextStyle(
          fontSize: 14, fontWeight: FontWeight.w700),
    ),
  );

  Widget textBox(TextEditingController ctrl,
      {bool readOnly = false, IconData? icon}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      child: TextField(
        controller: ctrl,
        readOnly: readOnly,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          suffixIcon:
          icon != null ? Icon(icon, color: Colors.grey) : null,
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 14, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget genderDropdown() {
    return DropdownButtonFormField<String>(
      value: gender,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border:
        OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: ["Nam", "Nữ", "Khác"]
          .map((g) => DropdownMenuItem(value: g, child: Text(g)))
          .toList(),
      onChanged: (v) => setState(() => gender = v!),
    );
  }

  Future<void> pickBirthDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      initialDate: birthDate ?? DateTime(2000),
    );

    if (date != null) {
      setState(() {
        birthDate = date;
        birthCtrl.text = formatDate(date);
      });
    }
  }

  Future<void> pickNewAvatar() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => newAvatar = File(picked.path));
    }
  }

  Future<void> updateUserInfo() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final user = auth.user!;
    final userId = getInt(user, ["UserID", "userID"])!;

    final birthIso =
    birthDate != null ? FormatUtils.toDateString(birthDate!) : null;

    setState(() => loading = true);

    String? uploadedAvatarUrl;

    if (newAvatar != null) {
      uploadedAvatarUrl =
      await AuthService().uploadAvatar(userId, newAvatar!);
    }

    final res = await AuthService().updateUser(
      userId: userId,
      fullName: fullNameCtrl.text.trim(),
      email: emailCtrl.text.trim(),
      phone: phoneCtrl.text.trim(),
      gender: gender,
      birthDate: birthIso,
      avatar: uploadedAvatarUrl != null
          ? uploadedAvatarUrl.split("/").last
          : user["Avatar"],
    );

    setState(() => loading = false);

    if (res != null && res["success"] == true) {
      await auth.updateUser(res["data"]);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 10),
                Text("Cập nhật thành công",
                    style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  String getMaskedPhone(String phone) {
    if (phone.length < 4) return phone;
    return phone.substring(0, 3) +
        "****" +
        phone.substring(phone.length - 3);
  }
}
