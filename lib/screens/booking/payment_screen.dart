import 'package:flutter/material.dart';
import 'paypal_payment_screen.dart';
import 'invoice_screen.dart';
import '/services/payment_service.dart';
import '/services/booking_service.dart';

class PaymentScreen extends StatefulWidget {
  final int totalAmount;
  final dynamic profile; // profile = { UserID, ProfileID, FullName, Phone }
  final List<Map<String, dynamic>> items;

  const PaymentScreen({
    super.key,
    required this.totalAmount,
    required this.profile,
    required this.items,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final Color primary = const Color(0xFF0077B6);

  // -----------------------------------------------
  // 🔹 LẤY USERID & PROFILEID AN TOÀN
  // -----------------------------------------------
  int get _userId {
    return widget.profile["UserID"] ??
        widget.profile["userID"] ??
        widget.profile["userId"] ??
        widget.profile["Id"] ??
        widget.profile["id"] ??
        0;
  }

  String get _profileId {
    return widget.profile["ProfileID"] ??
        widget.profile["profileID"] ??
        widget.profile["profileId"] ??
        "";
  }

  // -----------------------------------------------
  // 🔹 GO TO PAYPAL
  // -----------------------------------------------
  void _goToPayPal() async {
    final usdAmount = widget.totalAmount / 24000;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PayPalPaymentScreen(amount: usdAmount),
      ),
    );

    if (result == null || result["status"] != "success") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Thanh toán không thành công.")),
      );
      return;
    }

    final String transactionId = result["transactionId"] ?? "UNKNOWN";

    // ============================================
    // 🔥 TẠO BOOKING CHO TỪNG CHUYÊN KHOA
    // ============================================
    List<Map<String, dynamic>> createdBookings = [];
    Map<String, dynamic>? lastBookingRes; // ⭐ LƯU RESPONSE BOOKING CUỐI

    for (var item in widget.items) {
      final scheduleId = item["scheduleId"] ?? item["ScheduleID"] ?? 0;
      final timeSlotId = item["timeSlotId"] ?? item["TimeSlotID"] ?? 0;

      final String bookingDate =
          item["dateString"] ??
              (item["date"] is DateTime
                  ? item["date"].toString().split(" ").first
                  : "");

      print("📌 Creating booking:");
      print("Schedule=$scheduleId, TimeSlot=$timeSlotId, Date=$bookingDate");

      // ----- CALL API -----
      Map<String, dynamic> bookingRes;
      try {
        bookingRes = await BookingService().createBooking(
          userId: _userId,
          profileId: _profileId,
          scheduleId: scheduleId,
          timeSlotId: timeSlotId,
          bookingDate: bookingDate,
          transactionId: transactionId,
          note: "",
        );
        lastBookingRes = bookingRes; // ⭐ LƯU BOOKING CUỐI
      } catch (e) {
        print("❌ Booking error: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Không thể tạo booking: $e")),
        );
        return;
      }

      final appointmentId = bookingRes["appointmentId"];
      final bookingId = bookingRes["bookingId"];

      createdBookings.add({
        "bookingId": bookingId,
        "appointmentId": appointmentId,
      });

      // ----- LƯU PAYMENT TỪNG BOOKING -----
      try {
        await PaymentService().createPayment({
          "AppointmentID": appointmentId,
          "BookingID": bookingId,
          "UserID": _userId,
          "Amount": widget.totalAmount, // hoặc chia đều
          "Method": "PayPal",
          "TransactionID": transactionId,
          "Status": "success",
        });
      } catch (e) {
        print("❌ Payment error: $e");
      }
    }

    print("🎉 TOTAL BOOKINGS CREATED = ${createdBookings.length}");

    // ============================================
    // 🔥 LẤY STT TỪ API (BOOKING CUỐI)
    // ============================================
    final int sttToShow = lastBookingRes?["stt"] ?? 1;

    // ============================================
    // 🔥 CHUYỂN SANG INVOICE
    // ============================================
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => InvoiceScreen(
          profile: widget.profile,
          items: widget.items,
          totalAmount: widget.totalAmount,
          transactionId: transactionId,
          paidAt: DateTime.now(),
          stt: sttToShow, // ⭐ STT THẬT TỪ API
        ),
      ),
    );
  }

  // -----------------------------------------------
  // UI
  // -----------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F7FF),
      appBar: AppBar(
        title: const Text(
          "Thông tin thanh toán",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0.5,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              "Vui lòng kiểm tra thông tin đăng ký và chọn phương thức thanh toán.",
              style: TextStyle(color: Colors.grey[700]),
              textAlign: TextAlign.center,
            ),
          ),
          const Divider(height: 1),
          _buildPayPalOption(),
          const SizedBox(height: 20),
          _buildTotalSection(),
          const Spacer(),
          _buildButtons(),
        ],
      ),
    );
  }

  Widget _buildPayPalOption() => Container(
    padding: const EdgeInsets.all(16),
    color: Colors.white,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("Phương thức thanh toán",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Row(
          children: [
            Image.asset(
              'assets/icons/paypal.png',
              height: 26,
            ),
            const SizedBox(width: 8),
            const Text("PayPal", style: TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Icon(Icons.check_circle, color: Colors.green[500]),
          ],
        ),
      ],
    ),
  );

  Widget _buildTotalSection() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    color: Colors.white,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("Tổng tiền khám:",
            style: TextStyle(fontWeight: FontWeight.bold)),
        Text(
          "${widget.totalAmount.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}đ",
          style: const TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.bold,
              fontSize: 18),
        ),
      ],
    ),
  );

  Widget _buildButtons() => Container(
    padding: const EdgeInsets.all(16),
    color: Colors.white,
    child: Row(children: [
      Expanded(
        child: OutlinedButton(
          onPressed: () => Navigator.pop(context),
          style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: BorderSide(color: primary),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
          child: Text("Quay lại",
              style:
              TextStyle(color: primary, fontWeight: FontWeight.bold)),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: ElevatedButton(
          onPressed: _goToPayPal,
          style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
          child: const Text("Thanh toán",
              style: TextStyle(color: Colors.white)),
        ),
      ),
    ]),
  );
}
