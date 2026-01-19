import 'package:flutter/material.dart';
import 'package:health_care_app/services/booking_service.dart';

class BookingInvoiceItem extends StatelessWidget {
  final Map<String, dynamic> booking;
  final VoidCallback onCancelled;

  const BookingInvoiceItem({
    super.key,
    required this.booking,
    required this.onCancelled,
  });

  // Format VND
  String _formatPrice(int vnd) {
    return vnd.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
          (m) => '${m[1]}.',
    ) + " đ";
  }

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final Color blue = const Color(0xFF007BFF);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            "Bệnh viện Thành Tâm TP. Hồ Chí Minh",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            "475A Điện Biên Phủ, Phường Thạnh Mỹ Tây, TP.HCM",
            style: TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 12),

          const Text(
            "PHIẾU KHÁM BỆNH",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            "Chuyên khoa: ${b["specialtyName"]}",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 6),

          Text(
            "Phòng ${b["room"] ?? "--"}",
            style: TextStyle(
              fontSize: 16,
              color: blue,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          // STT
          CircleAvatar(
            radius: 35,
            backgroundColor: Colors.green.shade50,
            child: Text(
              "${b["stt"] ?? "--"}",
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: blue,
              ),
            ),
          ),

          const SizedBox(height: 20),

          info("Họ tên:", b["fullName"]),
          info("Mã người bệnh:", b["profileId"]),
          info("Ngày khám:", b["bookingDate"]),
          info("Giờ khám dự kiến:", "${b["startTime"]} - ${b["endTime"]}"),
          info("Tiền khám:", _formatPrice(b["price"])),
          info("Đối tượng:", "Không BHYT"),

          const SizedBox(height: 16),

          const Text(
            "Vui lòng đến phòng khám trước 15–30 phút để làm thủ tục.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13),
          ),

          const SizedBox(height: 16),

          if (b["status"] == "paid")
            IconButton(
              onPressed: () => _showCancelConfirm(context, b["bookingId"]),
              icon: const Icon(Icons.delete, color: Colors.red, size: 30),
            )
        ],
      ),
    );
  }

  /// UI HIỂN THỊ DÒNG
  Widget info(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(value?.toString() ?? "--"),
          ),
        ],
      ),
    );
  }

  /// POPUP XÁC NHẬN HỦY
  void _showCancelConfirm(BuildContext context, int bookingId) async {
    final Color primary = const Color(0xFF0066CC);

    bool confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Xác nhận hủy lịch",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: primary,
          ),
        ),
        content: const Text(
          "Bạn có chắc muốn hủy lịch không?\n\n"
              "• Hủy trước 24 giờ: hoàn 50%\n"
              "• Hủy trước 12 giờ: hoàn 30%\n"
              "• Trong vòng 12 giờ: không thể hủy",
          style: TextStyle(fontSize: 15),
        ),
        actionsPadding: const EdgeInsets.only(bottom: 12, right: 14),
        actions: [
          TextButton(
            child: const Text("Không"),
            onPressed: () => Navigator.pop(context, false),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primary),
            child: const Text("Xác nhận", style: TextStyle(color: Colors.white)),
            onPressed: () => Navigator.pop(context, true),
          )
        ],
      ),
    );

    if (confirm != true) return;

    _processCancel(context, bookingId);
  }

  /// XỬ LÝ HỦY LỊCH
  void _processCancel(BuildContext context, int bookingId) async {
    try {
      final result = await BookingService().cancelBooking(bookingId);

      // THÀNH CÔNG
      if (result["success"] == true) {
        _showSuccess(context,
            "Hủy lịch thành công!\nHoàn lại: ${result["refundAmount"]} VNĐ");

        onCancelled();
        return;
      }

      // THẤT BẠI (có message từ server)
      _showError(context, result["message"] ?? "Không thể hủy lịch.");

    } catch (e) {
      // DIO LỖI KẾT NỐI HOẶC HTTP 400
      _showError(context, "Không thể kết nối đến máy chủ.\n$e");
    }
  }

  /// HIỆN DIALOG THÀNH CÔNG
  void _showSuccess(BuildContext context, String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Thành công"),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Đóng"),
          )
        ],
      ),
    );
  }

  /// HIỆN DIALOG LỖI
  void _showError(BuildContext context, String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Không thể hủy lịch"),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Đóng"),
          )
        ],
      ),
    );
  }
}
