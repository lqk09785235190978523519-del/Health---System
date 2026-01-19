import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final fullNameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();

  String gender = "Nam";
  DateTime? birthDate;

  bool showPass = false;
  bool showConfirm = false;
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 40),
            const Text("Đăng ký", style: TextStyle(fontSize: 22)),
            const SizedBox(height: 20),

            TextField(controller: fullNameCtrl, decoration: _input("Họ tên", Icons.person)),
            const SizedBox(height: 12),

            TextField(controller: emailCtrl, decoration: _input("Email", Icons.email)),
            const SizedBox(height: 12),

            TextField(controller: phoneCtrl, decoration: _input("SĐT", Icons.phone)),
            const SizedBox(height: 12),

            DropdownButtonFormField(
              value: gender,
              decoration: _input("Giới tính", Icons.people),
              items: ["Nam", "Nữ", "Khác"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => gender = v!),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: passCtrl,
              obscureText: !showPass,
              decoration: _input(
                "Mật khẩu",
                Icons.lock,
                suffix: IconButton(
                  icon: Icon(showPass ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => showPass = !showPass),
                ),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: confirmCtrl,
              obscureText: !showConfirm,
              decoration: _input(
                "Xác nhận",
                Icons.lock_reset,
                suffix: IconButton(
                  icon: Icon(showConfirm ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => showConfirm = !showConfirm),
                ),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: loading
                  ? null
                  : () async {
                setState(() => loading = true);

                final res = await auth.registerUser(
                  fullName: fullNameCtrl.text.trim(),
                  email: emailCtrl.text.trim(),
                  password: passCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  gender: gender,
                  birthDate: birthDate?.toIso8601String(),
                );

                if (res != null && res["success"] == true) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Đăng ký thành công")),
                  );
                  Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()));
                }

                setState(() => loading = false);
              },
              child: loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Đăng ký"),
            ),

            TextButton(
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              ),
              child: const Text("Đã có tài khoản? Đăng nhập"),
            )
          ],
        ),
      ),
    );
  }

  InputDecoration _input(String label, IconData icon, {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
