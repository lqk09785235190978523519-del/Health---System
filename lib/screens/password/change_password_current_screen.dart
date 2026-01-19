import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health_care_app/providers/auth_provider.dart';
import 'package:health_care_app/services/auth_service.dart';
import 'package:health_care_app/utils/data_utils.dart';
import 'change_password_new_screen.dart';

class ChangePasswordCurrentScreen extends StatefulWidget {
  const ChangePasswordCurrentScreen({super.key});

  @override
  State<ChangePasswordCurrentScreen> createState() =>
      _ChangePasswordCurrentScreenState();
}

class _ChangePasswordCurrentScreenState
    extends State<ChangePasswordCurrentScreen> {
  final passCtrl = TextEditingController();
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final user = auth.user;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Không tìm thấy thông tin user")),
      );
    }

    final userId = getInt(user, ["UserID", "userId"]);

    // màu UMC
    const primary = Color(0xFF0077B6);
    const bg = Color(0xFFF2F7FF);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.6,
        centerTitle: true,
        title: const Text(
          "Xác nhận mật khẩu",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              "Vui lòng nhập mật khẩu hiện tại để tiếp tục thay đổi mật khẩu.",
              style: TextStyle(fontSize: 15, color: Colors.black54),
            ),

            const SizedBox(height: 28),

            // INPUT FIELD
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.blueGrey.shade100),
              ),
              child: TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Mật khẩu hiện tại",
                  border: InputBorder.none,
                ),
              ),
            ),

            const SizedBox(height: 30),

            // BUTTON
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: loading
                    ? null
                    : () async {
                  if (userId == null) return;
                  setState(() => loading = true);

                  final res = await AuthService().verifyCurrentPassword(
                    userId: userId,
                    currentPassword: passCtrl.text.trim(),
                  );

                  setState(() => loading = false);

                  if (res != null && res["success"] == true) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ChangePasswordNewScreen(userId: userId),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Sai mật khẩu, vui lòng thử lại"),
                      ),
                    );
                  }
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),

                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                  "Tiếp tục",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
