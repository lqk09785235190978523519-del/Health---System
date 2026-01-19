import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/data_utils.dart';
import 'profile_update_screen.dart';
import 'login_screen.dart';
import 'password/change_password_current_screen.dart';
import '../config/api_config.dart';

class PersonalScreen extends StatelessWidget {
  const PersonalScreen({super.key});

  final Color primary = const Color(0xFF0077B6);

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user ?? {};

    final fullName = getStr(user, ["FullName", "fullName"], def: "Người dùng");
    final email = getStr(user, ["Email", "email"], def: "Không có email");
    final gender = getStr(user, ["Gender", "gender"], def: "Nam").toLowerCase();

    // =============================
    // 🔵 Load avatar từ server
    // =============================
    String? avatar = getStr(user, ["Avatar", "avatar"]);
    ImageProvider avatarImg;

    if (avatar != null && avatar.isNotEmpty && !avatar.contains("http")) {
      avatarImg = NetworkImage("${ApiConfig.avatarBaseUrl}/$avatar");
    } else if (avatar != null && avatar.startsWith("http")) {
      avatarImg = NetworkImage(avatar);
    } else {
      avatarImg = AssetImage(
        gender.contains("nữ") ? "assets/images/avaFemale.png" : "assets/images/avaMale.png",
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFEAF4FF),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.6,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          "Cá nhân",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      body: Column(
        children: [
          // 🔵 HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 26),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4FC3F7), Color(0xFF0077B6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(26),
                bottomRight: Radius.circular(26),
              ),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 43,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 40,
                    backgroundImage: avatarImg,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  fullName,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  email,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          Expanded(
            child: ListView(
              children: [
                _menuItem(
                  context,
                  icon: Icons.person_outline,
                  title: "Thông tin cá nhân",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProfileUpdateScreen(),
                      ),
                    );
                  },
                ),
                _menuItem(
                  context,
                  icon: Icons.lock_outline,
                  title: "Thay đổi mật khẩu",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ChangePasswordCurrentScreen(),
                      ),
                    );
                  },
                ),
                _menuItem(
                  context,
                  icon: Icons.privacy_tip_outlined,
                  title: "Chính sách bảo mật",
                  onTap: () {},
                ),
                _menuItem(
                  context,
                  icon: Icons.article_outlined,
                  title: "Quy định sử dụng",
                  onTap: () {},
                ),

                const SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.logout),
                    label: const Text("Đăng xuất", style: TextStyle(fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () async {
                      await auth.logout();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                            (route) => false,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 🌟 NEW UI FOR CARD — Đẹp như UMC Care
  Widget _menuItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        required Function onTap,
      }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 3,
      shadowColor: Colors.black26,   // <-- KHÔNG CÒN HỒNG
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      color: Colors.white,           // <-- CARD TRẮNG 100%
      child: ListTile(
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: const Color(0xFFE3F2FD), // nền xanh nhạt
          child: Icon(icon, color: const Color(0xFF0077B6)),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: Colors.black87,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () => onTap(),
      ),
    );
  }
}
