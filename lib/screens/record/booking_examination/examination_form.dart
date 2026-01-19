import 'package:flutter/material.dart';
import 'package:health_care_app/services/booking_service.dart';
import 'booking_filter_sheet.dart';
import 'package:health_care_app/widgets/booking_invoice_item.dart';

class ExaminationForm extends StatefulWidget {
  final int userId;
  final String profileId;
  final String fullName;

  const ExaminationForm({
    super.key,
    required this.userId,
    required this.profileId,
    required this.fullName,
  });

  @override
  State<ExaminationForm> createState() => _ExaminationFormState();
}

class _ExaminationFormState extends State<ExaminationForm>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final BookingService _service = BookingService();

  List<dynamic> data = [];
  bool loading = true;

  String selectedProfile = "all";
  String? fromDate;
  String? toDate;
  String sort = "newest";

  final Color primaryBlue = const Color(0xFF007BFF);
  final Color bgColor = const Color(0xFFF7FAFF);

  @override
  void initState() {
    super.initState();
    selectedProfile = widget.profileId;

    _tabController = TabController(length: 3, vsync: this);
    loadData();

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) loadData();
    });
  }

  Future<void> loadData() async {
    setState(() => loading = true);

    String status = _tabController.index == 0
        ? "paid"
        : _tabController.index == 1
        ? "examined"
        : "cancelled";

    data = await _service.filterBookings(
      userId: widget.userId,
      status: status,
      profileId: selectedProfile,
      from: fromDate,
      to: toDate,
      sort: sort,
    );

    setState(() => loading = false);
  }

  void openFilter() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => BookingFilterSheet(
        selectedProfile: selectedProfile,
        fromDate: fromDate,
        toDate: toDate,
        sort: sort,
        userId: widget.userId,
        onChange: (p, f, t, s) {
          selectedProfile = p;
          fromDate = f;
          toDate = t;
          sort = s;
          loadData();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text(
          "Phiếu khám",
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              icon: const Icon(Icons.filter_alt_rounded, size: 20),
              label: const Text("Lọc"),
              onPressed: openFilter,
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: primaryBlue,
          unselectedLabelColor: Colors.black54,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          indicatorColor: primaryBlue,
          tabs: const [
            Tab(text: "Đã thanh toán"),
            Tab(text: "Đã khám"),
            Tab(text: "Đã hủy"),
          ],
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : data.isEmpty
          ? buildEmptyView()
          : buildList(),
    );
  }

  Widget buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset("assets/images/empty.png", width: 180),
          const SizedBox(height: 16),
          const Text(
            "Không có dữ liệu!",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            "Các phiếu khám sẽ được hiển thị tại đây, vui lòng quay lại sau.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }

  /// ⭐ DANH SÁCH PHIẾU KHÁM (DẠNG INVOICE)
  Widget buildList() {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 12, bottom: 40),
      itemCount: data.length,
      itemBuilder: (_, i) {
        final item = data[i];

        return BookingInvoiceItem(
          booking: item,
          onCancelled: () {
            loadData();
          },
        );
      },
    );
  }

  void showMessageDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(message),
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
