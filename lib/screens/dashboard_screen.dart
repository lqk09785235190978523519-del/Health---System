import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health_care_app/screens/record/health_records_screen.dart';
import 'package:health_care_app/screens/booking/select_profile_screen.dart';
import 'package:health_care_app/providers/auth_provider.dart';
import 'package:health_care_app/screens/login_screen.dart';
import 'package:health_care_app/screens/record/booking_examination/examination_form.dart';
import 'package:health_care_app/screens/health_monitoring/blood/select_profile_for_bp.dart';
import 'package:health_care_app/screens/health_monitoring/weight/select_profile_for_weight.dart';

import '../config/api_config.dart';
import '../utils/data_utils.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _getUserName(Map<String, dynamic>? user) {
    if (user == null) return "Người dùng";

    return user["FullName"]?.toString() ??
        user["fullName"]?.toString() ??
        user["name"]?.toString() ??
        "Người dùng";
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;

    final Color primary = const Color(0xFF0077B6);
    final Color bg = const Color(0xFFEAF4FF);

    String? avatar = getStr(user, ["Avatar", "avatar"]);
    String gender = getStr(user, ["Gender", "gender"], def: "Nam").toLowerCase();

    ImageProvider avatarImg;

    if (avatar != null && avatar.isNotEmpty && avatar.startsWith("http")) {
      avatarImg = NetworkImage(avatar);
    } else if (avatar != null && avatar.isNotEmpty) {
      avatarImg = NetworkImage("${ApiConfig.avatarBaseUrl}/$avatar");
    } else {
      avatarImg = AssetImage(
        gender.contains("nữ") || gender.contains("nu")
            ? "assets/images/avaFemale.png"
            : "assets/images/avaMale.png",
      );
    }

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        automaticallyImplyLeading: false,
        title: const Text("Trang chính", style: TextStyle(color: Colors.black)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: () {
              auth.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
              );
            },
          )
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Header ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Xin chào, ${_getUserName(user)} 👋",
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: primary.withOpacity(0.1),
                    child: CircleAvatar(
                      radius: 19,
                      backgroundImage: avatarImg,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),
              Text(
                "Chúc bạn một ngày tốt lành!",
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 20),

              // --- Grid Menu ---
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.15,
                  children: [
                    // Đặt khám
                    _menu(
                      context,
                      Icons.calendar_month,
                      "Đặt khám",
                      primary,
                          () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SelectProfileScreen(),
                          ),
                        );
                      },
                    ),

                    // Lịch sử khám
                    _menu(
                      context,
                      Icons.history,
                      "Lịch sử khám",
                      Colors.indigo,
                          () {
                        final user = Provider.of<AuthProvider>(context, listen: false).user;
                        final userId = user?["userID"] ?? user?["UserID"];

                        if (userId == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Không xác định được UserID")),
                          );
                          return;
                        }

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ExaminationForm(
                              userId: userId,
                              profileId: "all",
                              fullName: "Tất cả hồ sơ",
                            ),
                          ),
                        );
                      },
                    ),

                    _menu(
                      context,
                      Icons.health_and_safety,
                      "Hồ sơ sức khỏe",
                      Colors.teal,
                          () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const HealthRecordsScreen(),
                          ),
                        );
                      },
                    ),

                    // Theo dõi tại nhà
                    _menu(
                      context,
                      Icons.monitor_heart,
                      "Theo dõi tại nhà",
                      Colors.cyan,
                          () {
                        _openTrackingPopup(context);
                      },
                    ),

                    // Thanh toán
                    _menu(
                      context,
                      Icons.wallet,
                      "Thanh toán",
                      Colors.orange,
                          () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Thanh toán đang phát triển.")),
                        );
                      },
                    ),

                    // Tiêm chủng
                    _menu(
                      context,
                      Icons.vaccines,
                      "Tiêm chủng",
                      Colors.purpleAccent,
                          () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menu(
      BuildContext ctx,
      IconData icon,
      String label,
      Color color,
      VoidCallback onTap,
      ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black12.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.1),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openTrackingPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          "Theo dõi sức khỏe",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.monitor_heart, color: Colors.red),
              title: const Text("Huyết áp"),
              onTap: () {
                Navigator.pop(context);

                final user = Provider.of<AuthProvider>(context, listen: false).user;
                final userId = user?["UserID"] ?? user?["userID"];

                if (userId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Không xác định được UserID")),
                  );
                  return;
                }

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SelectProfileForBP(userId: userId),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.monitor_weight, color: Colors.blue),
              title: const Text("Cân nặng & Chiều cao (BMI)"),
              onTap: () {
                Navigator.pop(context);

                final user =
                    Provider.of<AuthProvider>(context, listen: false).user;
                final userId = user?["UserID"] ?? user?["userID"];

                if (userId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Không xác định được UserID")),
                  );
                  return;
                }

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SelectProfileForWeight(userId: userId),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
