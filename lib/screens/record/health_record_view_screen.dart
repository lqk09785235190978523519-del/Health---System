// lib/screens/health/health_record_view_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/health_record_service.dart';
import '../../utils/data_utils.dart';
import 'health_record_visit_detail_screen.dart';

class HealthRecordViewScreen extends StatefulWidget {
  final String profileId;
  final String fullName;

  const HealthRecordViewScreen({
    super.key,
    required this.profileId,
    required this.fullName,
  });

  @override
  State<HealthRecordViewScreen> createState() => _HealthRecordViewScreenState();
}

class _HealthRecordViewScreenState extends State<HealthRecordViewScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  DateTime fromDate = DateTime.now().subtract(const Duration(days: 365));
  DateTime toDate = DateTime.now();

  String selectedFilter = "don_thuoc";

  bool loading = false;
  List<dynamic> visits = [];

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 3, vsync: this);
    loadVisits();
  }

  Future<void> loadVisits() async {
    setState(() => loading = true);

    try {
      visits = await HealthRecordService().fetchVisits(widget.profileId);
    } catch (_) {}

    setState(() => loading = false);
  }

  String _fmt(DateTime d) => DateFormat("dd/MM/yyyy").format(d);

  // 🔵 FIX PICKER — Không khóa ngày tương lai nữa
  Future<void> pickFrom() async {
    final d = await showDatePicker(
      context: context,
      initialDate: fromDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => fromDate = d);
  }

  Future<void> pickTo() async {
    final d = await showDatePicker(
      context: context,
      initialDate: toDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => toDate = d);
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF0077B6);

    return Scaffold(
      backgroundColor: const Color(0xFFE7F1FB), // 🔵 background xanh chuẩn
      appBar: AppBar(
        title:
        Text(widget.fullName, style: const TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0.3,
        centerTitle: true,
        bottom: TabBar(
          controller: tabController,
          indicatorColor: primary,
          labelColor: primary,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: "Khám bệnh"),
            Tab(text: "Nhập viện"),
            Tab(text: "Khám sức khỏe"),
          ],
        ),
      ),
      body: TabBarView(
        controller: tabController,
        children: [
          tabKhamBenh(primary),
          const Center(child: Text("Chưa có dữ liệu")),
          const Center(child: Text("Chưa có dữ liệu")),
        ],
      ),
    );
  }

  Widget tabKhamBenh(Color primary) {
    return Column(
      children: [
        const SizedBox(height: 16),

        // ngày
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(child: dateBox("Từ ngày", _fmt(fromDate), pickFrom)),
              const SizedBox(width: 12),
              Expanded(child: dateBox("Đến ngày", _fmt(toDate), pickTo)),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // filter
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 10,
            children: [
              filterBtn("don_thuoc", "Đơn thuốc"),
              filterBtn("chi_dinh", "Phiếu chỉ định"),
              filterBtn("vien_phi", "Biên lai viện phí"),
            ],
          ),
        ),

        const SizedBox(height: 16),

        Expanded(
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : visits.isEmpty
              ? const Center(child: Text("Không có kết quả!"))
              : listVisits(),
        ),
      ],
    );
  }

  Widget dateBox(String text, String value, Function onTap) {
    return InkWell(
      onTap: () => onTap(),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text,
                      style:
                      const TextStyle(fontSize: 12, color: Colors.black54)),
                  Text(value,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const Icon(Icons.calendar_month, size: 20),
          ],
        ),
      ),
    );
  }

  Widget filterBtn(String key, String text) {
    final active = selectedFilter == key;

    return InkWell(
      onTap: () => setState(() => selectedFilter = key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF0A73FF) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: active ? Colors.white : Colors.black,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget listVisits() {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: visits.length,
      itemBuilder: (_, i) {
        final v = visits[i];
        final apptId = getInt(v, ["appointmentID"]) ?? 0;
        final specialty = getStr(v, ["specialtyName"]);
        final dateRaw = getStr(v, ["appointmentDate"]);
        final date = dateRaw.split(" ").first;

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.black12),
          ),
          child: ListTile(
            title: Text(
              specialty.isEmpty ? "Không rõ" : specialty,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text("Ngày khám: $date"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      HealthRecordVisitDetailScreen(appointmentId: apptId),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
