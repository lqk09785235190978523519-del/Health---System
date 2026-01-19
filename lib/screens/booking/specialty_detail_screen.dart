import 'package:flutter/material.dart';
import '../../utils/data_utils.dart';
import '../../utils/format_utils.dart';
import 'select_date_screen.dart';

class SpecialtyDetailScreen extends StatelessWidget {
  final Map<String, dynamic> specialty;
  final dynamic profile;

  const SpecialtyDetailScreen(
      {super.key, required this.specialty, required this.profile});

  bool get isSelectMode =>
      WidgetsBinding.instance.platformDispatcher.defaultRouteName == "select";

  @override
  Widget build(BuildContext context) {
    final Color primary = const Color(0xFF0077B6);

    final name =
    getStr(specialty, ['DepartmentName', 'name', 'departmentName']);
    final desc =
    getStr(specialty, ['Description', 'description', 'detail']);
    final price = getInt(specialty, ['Price', 'price']) ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F7FF),
      appBar: AppBar(
          title: Text(name,
              style: const TextStyle(
                  color: Colors.black, fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.black),
          elevation: 0.5),
      body: Column(children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black12.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 3))
                  ]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.local_hospital,
                            color: Color(0xFF0077B6))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(name,
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0077B6)))),
                    Text(formatPrice(price),
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black)),
                  ]),
                  const SizedBox(height: 16),
                  Text(desc.isEmpty ? 'Không có mô tả.' : desc,
                      style:
                      const TextStyle(fontSize: 15, height: 1.5)),
                  const SizedBox(height: 25),
                  const Divider(),
                  const SizedBox(height: 10),
                  const Text("Quy trình khám tại chuyên khoa",
                      style:
                      TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 8),
                  _step("1️⃣ Đăng ký khám và tiếp nhận hồ sơ."),
                  _step("2️⃣ Bác sĩ thăm khám, chẩn đoán sơ bộ."),
                  _step("3️⃣ Chỉ định xét nghiệm hoặc chẩn đoán hình ảnh."),
                  _step("4️⃣ Tư vấn điều trị và kê toa."),
                ],
              ),
            ),
          ),
        ),

        // BUTTON TIẾP TỤC
        Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => SelectDateScreen(
                            profile: profile,
                            specialty: specialty,
                          )));
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                child: const Text('Tiếp tục',
                    style:
                    TextStyle(fontSize: 16, color: Colors.white))))
      ]),
    );
  }

  Widget _step(String text) => Padding(
      padding: const EdgeInsets.only(top: 4.0),
      child: Text("• $text",
          style:
          const TextStyle(fontSize: 14, color: Colors.black87, height: 1.4)));
}
