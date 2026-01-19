import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health_care_app/services/auth_service.dart';
import 'package:health_care_app/providers/auth_provider.dart';
import '../login_screen.dart';

class ChangePasswordOtpScreen extends StatefulWidget {
  final int userId;
  final String newPassword;

  const ChangePasswordOtpScreen({
    super.key,
    required this.userId,
    required this.newPassword,
  });

  @override
  State<ChangePasswordOtpScreen> createState() =>
      _ChangePasswordOtpScreenState();
}

class _ChangePasswordOtpScreenState extends State<ChangePasswordOtpScreen> {
  final otpCtrl = TextEditingController();
  bool sending = false;
  bool verifying = false;

  int countdown = 30;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    sendOtp();
    startTimer();
  }

  void startTimer() {
    countdown = 30;
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (countdown == 0) {
        t.cancel();
      } else {
        setState(() {
          countdown--;
        });
      }
    });
  }

  Future<void> sendOtp() async {
    setState(() => sending = true);
    final res = await AuthService().sendOtp(widget.userId);
    setState(() => sending = false);

    if (res != null && res["success"]) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("OTP đã được gửi tới email của bạn!")),
      );
    }

    startTimer();
  }

  Future<void> verifyOtp() async {
    setState(() => verifying = true);

    final res = await AuthService().verifyOtp(widget.userId, otpCtrl.text.trim());

    if (res != null && res["success"]) {
      final change = await AuthService()
          .changePassword(userId: widget.userId, newPassword: widget.newPassword);

      if (change != null && change["success"]) {
        final auth = Provider.of<AuthProvider>(context, listen: false);
        await auth.logout();

        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            title: const Icon(Icons.check_circle, color: Colors.green, size: 70),
            content: const Text(
              "Thay đổi mật khẩu thành công!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          ),
        );

        await Future.delayed(const Duration(seconds: 2));
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("OTP không hợp lệ!")),
      );
    }

    setState(() => verifying = false);
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF0077B6);

    return Scaffold(
      backgroundColor: const Color(0xFFE9F3FF),
      appBar: AppBar(
        title: const Text("Xác nhận OTP", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(
            child: Column(
              children: [
                Icon(Icons.mark_email_read, size: 80, color: primary),
                const SizedBox(height: 10),
                const Text(
                  "Nhập mã OTP",
                  style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const Text(
                  "Mã OTP đã được gửi về email của bạn",
                  style: TextStyle(color: Colors.black54, fontSize: 15),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // OTP INPUT
          TextField(
            controller: otpCtrl,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: InputDecoration(
              counterText: "",
              filled: true,
              fillColor: Colors.white,
              hintText: "Nhập 6 số OTP",
              hintStyle: const TextStyle(color: Colors.black38),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: primary, width: 2),
              ),
            ),
          ),

          const SizedBox(height: 30),

          // BUTTON
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: verifying ? null : verifyOtp,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: verifying
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Xác nhận", style: TextStyle(fontSize: 17)),
            ),
          ),

          const SizedBox(height: 20),

          // RESEND OTP
          Center(
            child: TextButton(
              onPressed: countdown == 0 && !sending ? sendOtp : null,
              child: sending
                  ? const CircularProgressIndicator()
                  : Text(
                countdown == 0
                    ? "Gửi lại mã OTP"
                    : "Gửi lại OTP sau $countdown s",
                style: TextStyle(
                    color: countdown == 0 ? primary : Colors.grey,
                    fontSize: 16),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }
}
