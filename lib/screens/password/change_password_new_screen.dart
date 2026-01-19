// lib/screens/password/change_password_new_screen.dart
import 'package:flutter/material.dart';
import 'change_password_otp_screen.dart';

class ChangePasswordNewScreen extends StatefulWidget {
  final int userId;

  const ChangePasswordNewScreen({super.key, required this.userId});

  @override
  State<ChangePasswordNewScreen> createState() =>
      _ChangePasswordNewScreenState();
}

class _ChangePasswordNewScreenState extends State<ChangePasswordNewScreen> {
  final newPassCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();

  bool passVisible = false;
  bool confirmVisible = false;

  bool hasUpper = false;
  bool hasNumber = false;
  bool minLength = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2FBFC),
      appBar: AppBar(
        title: const Text("Tạo mật khẩu mới"),
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: Colors.black87,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Tạo mật khẩu mới",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0077B6),
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              "Mật khẩu phải thỏa các điều kiện sau:",
              style: TextStyle(color: Colors.black54, fontSize: 15),
            ),

            const SizedBox(height: 20),

            // ================= PASSWORD =================
            TextField(
              controller: newPassCtrl,
              obscureText: !passVisible,
              onChanged: (value) {
                validatePassword(value);
                setState(() {});
              },
              decoration: InputDecoration(
                labelText: "Mật khẩu mới",
                labelStyle: const TextStyle(color: Color(0xFF0077B6)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFF0077B6), width: 2),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    passVisible ? Icons.visibility : Icons.visibility_off,
                    color: const Color(0xFF0077B6),
                  ),
                  onPressed: () => setState(() => passVisible = !passVisible),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // ================= CONFIRM PASSWORD =================
            TextField(
              controller: confirmCtrl,
              obscureText: !confirmVisible,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: "Xác nhận mật khẩu",
                labelStyle: const TextStyle(color: Color(0xFF0077B6)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFF0077B6), width: 2),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    confirmVisible ? Icons.visibility : Icons.visibility_off,
                    color: const Color(0xFF0077B6),
                  ),
                  onPressed: () =>
                      setState(() => confirmVisible = !confirmVisible),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ================= CONDITIONS =================
            passwordCondition("Ít nhất 6 ký tự", minLength),
            passwordCondition("Có chữ in hoa (A-Z)", hasUpper),
            passwordCondition("Có ít nhất 1 số", hasNumber),
            passwordCondition(
              "Mật khẩu và xác nhận phải giống nhau",
              newPassCtrl.text.trim() == confirmCtrl.text.trim() &&
                  confirmCtrl.text.trim().isNotEmpty,
            ),

            const SizedBox(height: 30),

            // ================= BUTTON =================
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: canContinue()
                    ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangePasswordOtpScreen(
                        userId: widget.userId,
                        newPassword: newPassCtrl.text.trim(),
                      ),
                    ),
                  );
                }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0077B6),
                  disabledBackgroundColor: Colors.grey[400],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  "Tiếp tục",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==============================
  // VALIDATE
  // ==============================
  void validatePassword(String pass) {
    minLength = pass.length >= 6;
    hasUpper = RegExp(r'[A-Z]').hasMatch(pass);
    hasNumber = RegExp(r'[0-9]').hasMatch(pass);
  }

  bool canContinue() {
    return minLength &&
        hasUpper &&
        hasNumber &&
        newPassCtrl.text.trim() == confirmCtrl.text.trim() &&
        confirmCtrl.text.isNotEmpty;
  }

  Widget passwordCondition(String text, bool ok) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle : Icons.radio_button_unchecked,
            color: ok ? Colors.green : Colors.grey,
            size: 20,
          ),
          const SizedBox(width: 10),
          Text(
            text,
            style: TextStyle(
              color: ok ? Colors.green : Colors.grey,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
