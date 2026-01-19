import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import 'main_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool loading = false;
  bool showPassword = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final authService = AuthService();

    return Scaffold(
      backgroundColor: const Color(0xFFF2FBFC),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Image.asset('assets/icons/hospital_logo.png', height: 90),
              const SizedBox(height: 20),
              const Text("Đăng nhập", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              _form(auth, authService),
            ],
          ),
        ),
      ),
    );
  }

  Widget _form(AuthProvider auth, AuthService authService) {
    return Column(
      children: [
        TextField(
          controller: emailCtrl,
          decoration: _input("Email", Icons.email),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: passCtrl,
          obscureText: !showPassword,
          decoration: _input(
            "Mật khẩu",
            Icons.lock,
            suffix: IconButton(
              icon: Icon(showPassword ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => showPassword = !showPassword),
            ),
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: loading
              ? null
              : () async {
            setState(() => loading = true);

            final res = await authService.loginUser(
              emailCtrl.text.trim(),
              passCtrl.text.trim(),
            );

            if (res != null && res["success"] == true) {
              await auth.saveLoginData(res["token"], res["data"]);

              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const MainScreen()),
                );
              }
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Sai email hoặc mật khẩu")),
              );
            }

            setState(() => loading = false);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00B4D8),
            minimumSize: const Size.fromHeight(48),
          ),
          child: loading
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text("Đăng nhập"),
        ),

        TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RegisterScreen()),
          ),
          child: const Text("Chưa có tài khoản? Đăng ký"),
        ),
      ],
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
