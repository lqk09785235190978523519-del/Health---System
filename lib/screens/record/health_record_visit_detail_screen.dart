// lib/screens/health/health_record_visit_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/health_record_service.dart';
import '../../utils/data_utils.dart';

class HealthRecordVisitDetailScreen extends StatefulWidget {
  final int appointmentId;

  const HealthRecordVisitDetailScreen({super.key, required this.appointmentId});

  @override
  State<HealthRecordVisitDetailScreen> createState() =>
      _HealthRecordVisitDetailScreenState();
}

class _HealthRecordVisitDetailScreenState
    extends State<HealthRecordVisitDetailScreen> {
  bool loading = true;
  Map<String, dynamic>? detail;

  final Color primary = const Color(0xFF0077B6);

  @override
  void initState() {
    super.initState();
    loadDetail();
  }

  Future<void> loadDetail() async {
    detail = await HealthRecordService().fetchVisitDetail(widget.appointmentId);
    if (mounted) setState(() => loading = false);
  }

  String _fmt(String raw) {
    try {
      return DateFormat("dd/MM/yyyy").format(DateTime.parse(raw));
    } catch (_) {
      return raw;
    }
  }

  // ⭐ UI Card Section
  Widget section(String title, IconData icon, Widget child) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black12.withOpacity(0.05), blurRadius: 6),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: primary, size: 22),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE7F1FB),
      appBar: AppBar(
        title: const Text("Chi tiết lần khám", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0.4,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : detail == null
          ? const Center(child: Text("Không có dữ liệu"))
          : buildBody(),
    );
  }

  Widget buildBody() {
    final date = getStr(detail, ["appointmentDate"]);
    final specialty = getStr(detail, ["specialtyName"]);
    final doctor = getStr(detail, ["doctorName"]);
    final room = getStr(detail, ["room"]);

    final diagnosis = getStr(detail, ["diagnosis"], def: "Không có chẩn đoán");

    final resultText = getStr(detail, ["resultText"], def: "Không có kết quả");

    final images = detail?["resultImages"] ?? [];

    /// ⭐ Toa thuốc từ PrescriptionItems
    final prescription = detail?["prescription"];

    final List prescriptionItems =
    prescription != null && prescription["items"] is List
        ? List<Map<String, dynamic>>.from(prescription["items"])
        : [];

    print("🧾 Prescription Items => $prescriptionItems");

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // --------------------------
          // 🔹 THÔNG TIN KHÁM
          // --------------------------
          section(
            "Thông tin khám",
            Icons.info_outline,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Ngày khám: ${_fmt(date)}"),
                Text("Khoa: $specialty"),
                Text("Bác sĩ: $doctor"),
                Text("Phòng: $room"),
              ],
            ),
          ),

          // --------------------------
          // 🔹 CHẨN ĐOÁN
          // --------------------------
          section("Chẩn đoán", Icons.assignment_turned_in_outlined, Text(diagnosis)),

          // --------------------------
          // 🔹 TOA THUỐC
          // --------------------------
        section(
          "Toa thuốc",
          Icons.local_pharmacy_outlined,
          prescriptionItems.isEmpty
              ? const Text("Không có toa thuốc")
              : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(prescriptionItems.length, (i) {
              final item = prescriptionItems[i];
              final medName = getStr(item, ["medicineName"]);
              final qty = getStr(item, ["quantity"]);
              final usage = getStr(item, ["usageTime"]);

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("💊 $medName",
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    Text("Số lượng: $qty"),
                    Text("Cách dùng: $usage"),
                  ],
                ),
              );
            }),
          ),
        ),

        // --------------------------
          // 🔹 KẾT QUẢ
          // --------------------------
          section("Kết quả", Icons.receipt_long_outlined, Text(resultText)),

          // --------------------------
          // 🔹 HÌNH ẢNH
          // --------------------------
          section(
            "Hình ảnh cận lâm sàng",
            Icons.image_outlined,
            (images is List && images.isNotEmpty)
                ? Column(
              children: List.generate(images.length, (i) {
                final url = images[i].toString();
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      url,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              }),
            )
                : const Text("Không có hình ảnh"),
          ),
        ],
      ),
    );
  }
}
