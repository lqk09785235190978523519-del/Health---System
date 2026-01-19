// lib/screens/health/health_profile_info_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:health_care_app/services/patient_service.dart';

class HealthProfileInfoScreen extends StatefulWidget {
  final Map<String, dynamic> profile; // RAW từ API

  const HealthProfileInfoScreen({super.key, required this.profile});

  @override
  State<HealthProfileInfoScreen> createState() =>
      _HealthProfileInfoScreenState();
}

class _HealthProfileInfoScreenState extends State<HealthProfileInfoScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _lastNameCtrl;
  late TextEditingController _firstNameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _birthDateCtrl;

  String? _gender;
  bool _loading = false;

  @override
  void initState() {
    super.initState();

    final raw = widget.profile;

    // -------------------------------------------
    // 🔥 FIX 1: FullName từ backend = fullName
    // -------------------------------------------
    String fullName = raw["fullName"] ?? "";

    List<String> parts = fullName.trim().split(" ");

    String lastName = "";
    String firstName = "";

    if (parts.length >= 2) {
      lastName = parts.sublist(0, parts.length - 1).join(" ");
      firstName = parts.last;
    } else {
      lastName = fullName;
      firstName = "";
    }

    _lastNameCtrl = TextEditingController(text: lastName);
    _firstNameCtrl = TextEditingController(text: firstName);

    // -------------------------------------------
    // 🔥 FIX 2: correct key "phone", "address", "birthDate"
    // -------------------------------------------
    _phoneCtrl = TextEditingController(text: raw["phone"] ?? "");
    _emailCtrl = TextEditingController(text: raw["email"] ?? "");
    _addressCtrl = TextEditingController(text: raw["address"] ?? "");

    // BirthDate dạng: "05/10/2004 12:00:00 SA"
    String dateRaw = raw["birthDate"] ?? "";
    String cleanDate = dateRaw.split(" ").first; // chỉ lấy dd/MM/yyyy

    _birthDateCtrl = TextEditingController(text: cleanDate);

    // -------------------------------------------
    // 🔥 FIX 3: Gender đúng key "gender"
    // -------------------------------------------
    _gender = raw["gender"] ?? "Khác";
  }

  Future<void> _pickDate() async {
    DateTime initial = DateTime(2000);

    try {
      if (_birthDateCtrl.text.isNotEmpty) {
        initial = DateFormat("dd/MM/yyyy").parse(_birthDateCtrl.text);
      }
    } catch (_) {}

    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      initialDate: initial,
    );

    if (date != null) {
      _birthDateCtrl.text = DateFormat("dd/MM/yyyy").format(date);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final data = {
      "ProfileID": widget.profile["profileID"],
      "UserID": widget.profile["userID"],
      "LastName": _lastNameCtrl.text.trim(),
      "FirstName": _firstNameCtrl.text.trim(),
      "Gender": _gender,
      "Phone": _phoneCtrl.text.trim(),
      "Email": _emailCtrl.text.trim(),
      "BirthDate": _birthDateCtrl.text.trim(),
      "Address": _addressCtrl.text.trim(),
    };

    try {
      await PatientService().updateProfile(data);

      if (mounted) Navigator.pop(context, {"reload": true});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi cập nhật hồ sơ: $e")),
      );
    }

    if (mounted) setState(() => _loading = false);
  }


  Future<void> _deleteProfile() async {
    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Xác nhận xóa"),
        content: const Text("Bạn chắc chắn muốn xóa hồ sơ này?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Hủy")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Xóa")),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await PatientService().deleteProfile(widget.profile["profileID"]);

      if (mounted) Navigator.pop(context, {"reload": true});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi xóa hồ sơ: $e")),
      );
    }
  }

  InputDecoration _dec(String label, {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey[100],
      suffixIcon: suffix,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primary = Color(0xFF0077B6);

    return Scaffold(
      backgroundColor: const Color(0xFFEAF4FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text("Thông tin hồ sơ",
            style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildInfoBox(),
              const SizedBox(height: 24),
              _buildButtons(primary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          TextFormField(
            controller: _lastNameCtrl,
            decoration: _dec("Họ"),
            validator: (v) => v!.isEmpty ? "Không được để trống" : null,
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _firstNameCtrl,
            decoration: _dec("Tên"),
            validator: (v) => v!.isEmpty ? "Không được để trống" : null,
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _phoneCtrl,
            decoration: _dec("Số điện thoại"),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _emailCtrl,
            decoration: _dec("Email"),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _birthDateCtrl,
            readOnly: true,
            decoration: _dec("Ngày sinh", suffix: const Icon(Icons.calendar_month)),
            onTap: _pickDate,
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: RadioListTile(
                  title: const Text("Nam"),
                  value: "Nam",
                  groupValue: _gender,
                  onChanged: (v) => setState(() => _gender = v),
                ),
              ),
              Expanded(
                child: RadioListTile(
                  title: const Text("Nữ"),
                  value: "Nữ",
                  groupValue: _gender,
                  onChanged: (v) => setState(() => _gender = v),
                ),
              ),
            ],
          ),

          TextFormField(
            controller: _addressCtrl,
            decoration: _dec("Địa chỉ"),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons(Color primary) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.delete_forever, color: Colors.red),
            label: const Text("XÓA HỒ SƠ", style: TextStyle(color: Colors.red)),
            onPressed: _deleteProfile,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _loading ? null : _saveProfile,
            style: ElevatedButton.styleFrom(backgroundColor: primary),
            child: _loading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text("LƯU", style: TextStyle(color: Colors.white)),
          ),
        ),
      ],
    );
  }
}
