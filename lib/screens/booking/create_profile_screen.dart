import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health_care_app/providers/auth_provider.dart';
import 'package:health_care_app/services/patient_service.dart';
import 'package:health_care_app/config/api_config.dart';

class CreateProfileScreen extends StatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final lastCtrl = TextEditingController();
  final firstCtrl = TextEditingController();
  final ageCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final mailCtrl = TextEditingController();
  final birthCtrl = TextEditingController();
  final addrCtrl = TextEditingController();

  String gender = "Nam";

  @override
  Widget build(BuildContext context) {
    final primary = const Color(0xFF0077B6);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        title: const Text("Tạo hồ sơ khám bệnh",
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            children: [

              _input("Họ và chữ lót", lastCtrl),
              _input("Tên", firstCtrl),
              _input("Tuổi", ageCtrl, number: true),
              _input("Số điện thoại", phoneCtrl),
              _input("Email", mailCtrl),

              _datePicker(),

              const SizedBox(height: 10),
              _genderField(),

              _input("Địa chỉ thường trú", addrCtrl),

              const SizedBox(height: 25),

              _submit(primary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _input(String label, TextEditingController controller, {bool number = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        validator: (v) => v!.isEmpty ? "Không được để trống" : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _datePicker() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: birthCtrl,
        readOnly: true,
        decoration: InputDecoration(
          labelText: "Ngày sinh",
          suffixIcon: const Icon(Icons.calendar_today_rounded),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white,
        ),
        onTap: () async {
          final d = await showDatePicker(
            context: context,
            firstDate: DateTime(1950),
            lastDate: DateTime.now(),
            initialDate: DateTime(2000),
          );

          if (d != null) {
            birthCtrl.text = "${d.year}-${d.month}-${d.day}";
          }
        },
      ),
    );
  }

  Widget _genderField() {
    return Row(
      children: [
        Radio(
          value: "Nam",
          groupValue: gender,
          onChanged: (v) => setState(() => gender = v!),
        ),
        const Text("Nam"),

        const SizedBox(width: 30),

        Radio(
          value: "Nữ",
          groupValue: gender,
          onChanged: (v) => setState(() => gender = v!),
        ),
        const Text("Nữ"),
      ],
    );
  }

  Widget _submit(Color primary) {
    return ElevatedButton(
      onPressed: () async {
        if (!_formKey.currentState!.validate()) return;

        // Lấy thông tin user từ Provider
        final auth = Provider.of<AuthProvider>(context, listen: false).user;

        print("=======================================");
        print("🔍 DEBUG AUTH PROVIDER USER = $auth");
        print("🔍 USER KEYS = ${auth?.keys}");
        print("=======================================");

        // FIX: Lấy UserID theo mọi dạng key có thể xảy ra
        final userId =
            auth?["UserID"] ??
                auth?["userID"] ??
                auth?["UserId"] ??
                auth?["userId"] ??
                auth?["id"];

        print("🔵 USERID AFTER NORMALIZATION = $userId");

        if (userId == null) {
          print("❌ ERROR: UserID vẫn null → Lỗi AuthProvider hoặc response login");
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Lỗi hệ thống: Không xác định được UserID")),
          );
          return;
        }

        // =============================
        // 📦 Body gửi lên API
        // =============================
        final body = {
          "UserID": userId,
          "LastName": lastCtrl.text,
          "FirstName": firstCtrl.text,
          "Age": int.tryParse(ageCtrl.text),
          "Gender": gender,
          "Phone": phoneCtrl.text,
          "Email": mailCtrl.text,
          "BirthDate": birthCtrl.text,
          "Address": addrCtrl.text,
          "HospitalID": 1, // backend yêu cầu field này
        };

        print("====================================");
        print("📤 DEBUG SENDING CREATE PROFILE");
        print("URL: ${ApiConfig.profiles}");
        print("BODY: $body");
        print("====================================");

        // Gửi API
        final response = await PatientService().createProfile(body);

        // =============================
        // 📥 Debug Response nhận về
        // =============================
        print("=========== API RESPONSE ===========");
        print(response);
        print("====================================");

        if (response == null) {
          print("❌ API trả về NULL → lỗi kết nối hoặc lỗi server");
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Không thể tạo hồ sơ!")),
          );
          return;
        }

        if (response.containsKey("profileID")) {
          print("🎉 SUCCESS → Tạo ProfileID = ${response["profileID"]}");

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Tạo hồ sơ thành công!")),
          );

          Navigator.pop(context, true);
        } else {
          print("❌ API không trả ProfileID");
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text("Lỗi API: ${response["Message"] ?? "Không rõ nguyên nhân"}")),
          );
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: const Text("Xác nhận"),
    );
  }
}
