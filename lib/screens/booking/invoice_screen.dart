import 'dart:math';
import 'package:flutter/material.dart';

class InvoiceScreen extends StatelessWidget {
  final dynamic profile; // thông tin profile (map)
  final List<Map<String, dynamic>> items;
  final int totalAmount;
  final String transactionId;
  final DateTime paidAt;
  final int stt; // số thứ tự phiếu (1,2,...)
  final String paymentMethod;

  const InvoiceScreen({
    super.key,
    required this.profile,
    required this.items,
    required this.totalAmount,
    required this.transactionId,
    required this.paidAt,
    required this.stt,
    this.paymentMethod = "PayPal",
  });

  // Random mã phiếu giống kiểu U25...
  String _randomCode() {
    final rnd = Random();
    final ts = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return "U$ts${rnd.nextInt(900) + 100}"; // U + epoch + 3 chữ số random
  }

  // Format giá tiền
  String _formatPrice(int vnd) {
    final s = vnd.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
          (m) => '${m[1]}.',
    );
    return '$s đ';
  }

  // Format date dd/MM/yyyy
  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final yyyy = d.year.toString();
    return "$dd/$mm/$yyyy";
  }

  String _formatDateTime(DateTime d) {
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return "${_formatDate(d)} • $hh:$mm";
  }

  String _profileField(dynamic p, List<String> keys, {String def = "-"}) {
    if (p == null) return def;
    if (p is Map) {
      for (final k in keys) {
        if (p.containsKey(k) && p[k] != null && p[k].toString().isNotEmpty) {
          return p[k].toString();
        }
      }
      return def;
    }
    return p.toString();
  }

  String _profileName(dynamic p) {
    return _profileField(p, ["FullName", "full_name", "fullName", "full", "name"],
        def: "-");
  }

  String _profilePhone(dynamic p) {
    return _profileField(p, ["Phone", "phone"], def: "-");
  }

  String _profileId(dynamic p) {
    return _profileField(p, ["ProfileID", "profileID", "profileId"], def: "-");
  }

  // lấy phòng / giờ từ items (lấy item đầu tiên nếu có)
  String _itemRoom() {
    if (items.isEmpty) return "-";
    final it = items.first;
    final doctor = it["doctor"] ?? it["Doctor"] ?? {};
    if (doctor is Map) {
      return (doctor["Room"] ?? doctor["room"] ?? "").toString();
    }
    // fallback to direct field
    return (it["room"] ?? it["Room"] ?? "-").toString();
  }

  String _itemTime() {
    if (items.isEmpty) return "-";
    final it = items.first;
    // item may contain 'time', or 'slot', or 'timeString'
    return (it["time"] ??
        it["timeString"] ??
        it["Time"] ??
        it["TimeSlot"] ??
        "-")
        .toString();
  }

  String _itemSpecialty() {
    if (items.isEmpty) return "-";
    final it = items.first;
    final sp = it["specialty"] ?? it["Specialty"] ?? {};
    if (sp is Map) {
      return (sp["DepartmentName"] ??
          sp["departmentName"] ??
          sp["Name"] ??
          sp["name"] ??
          "-")
          .toString();
    }
    return "-";
  }

  @override
  Widget build(BuildContext context) {
    final Color primary = const Color(0xFF2F8E3F); // green accent in sample
    final code = _randomCode();
    final profileName = _profileName(profile);
    final profilePhone = _profilePhone(profile);
    final profileId = _profileId(profile);
    final room = _itemRoom();
    final timeString = _itemTime();
    final specialty = _itemSpecialty();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          "PHIẾU KHÁM BỆNH",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.blue.shade200),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // header
                    Center(
                      child: Column(
                        children: [
                          const Text(
                            "Bệnh viện Thành Tâm TP. Hồ Chí Minh",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            "475A Điện Biên Phủ, Phường Thạnh Mỹ Tây, TP.HCM",
                            style: TextStyle(fontSize: 13),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            "PHIẾU KHÁM BỆNH",
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue),
                          ),
                          const SizedBox(height: 8),
                          Text("Mã phiếu: $code", style: const TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text("Mã giao dịch: $transactionId"),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // specialty + STT
                    Center(
                      child: Column(
                        children: [
                          Text(specialty, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text("Phòng ${room.isNotEmpty ? room : '-'}", style: TextStyle(fontSize: 16, color: primary, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: Colors.green.shade50,
                            child: Text(
                              "$stt",
                              style: TextStyle(fontSize: 30, color: primary, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // patient info
                    _rowInfo("Họ tên:", profileName),
                    _rowInfo("Mã người bệnh:", profileId),
                    _rowInfo("Ngày sinh:", profile["BirthDate"] ?? profile["birthDate"] ?? "-"),
                    _rowInfo("Giới tính:", profile["Gender"] ?? profile["gender"] ?? "-"),
                    // bỏ Tỉnh/TP (theo yêu cầu) — nếu muốn hiển thị thì thay đổi chỗ này
                    _rowInfo("Ngày khám:", _formatDate(paidAt)),
                    _rowInfo("Giờ khám dự kiến:", timeString.isNotEmpty ? timeString : "-"),
                    _rowInfo("Tiền khám:", _formatPrice(totalAmount)),
                    // bỏ mục BHYT (không hiển thị)

                    const SizedBox(height: 12),
                    const Text(
                      "Vui lòng đến trực tiếp phòng khám trước giờ hẹn 15–30 phút để làm thủ tục khám bệnh.",
                      style: TextStyle(fontSize: 13),
                    ),

                    const SizedBox(height: 8),
                    const Text(
                      "Ghi chú: Số thứ tự (STT) này chỉ có giá trị trong ngày khám.",
                      style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade800, padding: const EdgeInsets.symmetric(vertical: 14)),
                  onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                  child: const Text("Hoàn tất", style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rowInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 130, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
