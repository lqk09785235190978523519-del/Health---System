// lib/screens/booking/confirm_booking_screen.dart

import 'package:flutter/material.dart';
import 'specialty_list_screen.dart';
import 'select_date_screen.dart';
import 'select_time_doctor_screen.dart';
import 'payment_screen.dart';

import '/utils/profile_utils.dart';
import '/utils/data_utils.dart';
import '/utils/format_utils.dart';

class ConfirmBookingScreen extends StatefulWidget {
  final dynamic profile;
  final Map<String, dynamic>? initialSpecialty;
  final DateTime? initialDate;
  final String? initialTime;
  final Map<String, dynamic>? initialDoctor;

  const ConfirmBookingScreen({
    super.key,
    required this.profile,
    this.initialSpecialty,
    this.initialDate,
    this.initialTime,
    this.initialDoctor,
  });

  @override
  State<ConfirmBookingScreen> createState() => _ConfirmBookingScreenState();
}

class _ConfirmBookingScreenState extends State<ConfirmBookingScreen> {
  final Color primary = const Color(0xFF0077B6);

  List<Map<String, dynamic>> selectedSpecialties = [];
  bool showProfileDetail = false;

  @override
  void initState() {
    super.initState();

    // ---------------------------
    // 1) Normalize profile keys so downstream always find UserID/ProfileID
    // ---------------------------
    try {
      if (widget.profile is Map) {
        final p = widget.profile as Map;

        p['UserID'] = p['UserID'] ??
            p['UserId'] ??
            p['userId'] ??
            p['userID'] ??
            p['id'] ??
            p['Id'];

        p['ProfileID'] = p['ProfileID'] ??
            p['ProfileId'] ??
            p['profileId'] ??
            p['profileID'] ??
            p['Profile'] ??
            p['profile'];
      }
    } catch (_) {
      // ignore
    }

    // ---------------------------
    // 2) Initialize selectedSpecialties robustly
    // ---------------------------
    // Primary: constructor props
    if (widget.initialSpecialty != null &&
        widget.initialDoctor != null &&
        widget.initialDate != null &&
        widget.initialTime != null) {
      selectedSpecialties.add(_makeItemFromArgs(
        specialty: widget.initialSpecialty!,
        doctor: widget.initialDoctor!,
        date: widget.initialDate!,
        timeStr: widget.initialTime!,
      ));
    } else {
      // Fallback: sometimes route arguments may contain the payload
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map<String, dynamic>) {
        final sp = args['specialty'] as Map<String, dynamic>?;
        final doc = args['doctor'] as Map<String, dynamic>?;
        final date = args['date'] as DateTime?;
        final time = args['time'] as String?;
        if (sp != null && doc != null && date != null && time != null) {
          selectedSpecialties.add(_makeItemFromArgs(
            specialty: sp,
            doctor: doc,
            date: date,
            timeStr: time,
          ));
        }
      }
    }

    // Debug
    // print("ConfirmBooking init profile UserID=${widget.profile?['UserID']} ProfileID=${widget.profile?['ProfileID']}");
    // print("Selected specialties (init): $selectedSpecialties");
  }

  Map<String, dynamic> _makeItemFromArgs({
    required Map<String, dynamic> specialty,
    required Map<String, dynamic> doctor,
    required DateTime date,
    required String timeStr,
  }) {
    // Normalize scheduleId/timeSlotId keys
    final scheduleId = doctor['scheduleId'] ??
        doctor['ScheduleID'] ??
        doctor['ScheduleId'] ??
        doctor['scheduleID'] ??
        doctor['schedule'];

    final timeSlotId = doctor['timeSlotId'] ??
        doctor['TimeSlotID'] ??
        doctor['TimeSlotId'] ??
        doctor['timeSlotID'] ??
        doctor['timeSlot'];

    return {
      "specialty": specialty,
      "doctor": doctor,
      "date": date,
      "time": timeStr,
      "scheduleId": scheduleId,
      "timeSlotId": timeSlotId,
      "dateString": FormatUtils.toDateString(date),
    };
  }

  // =============================================================
  // THÊM mới chuyên khoa → ngày → giờ
  // =============================================================
  Future<void> _addSpecialtyFlow() async {
    final specialty = await Navigator.push<Map<String, dynamic>?>(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(arguments: "select"),
        builder: (_) => SpecialtyListScreen(profile: widget.profile),
      ),
    );
    if (specialty == null) return;

    final selectedDate = await Navigator.push<DateTime?>(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(arguments: "select"),
        builder: (_) =>
            SelectDateScreen(profile: widget.profile, specialty: specialty),
      ),
    );
    if (selectedDate == null) return;

    final doctorTime = await Navigator.push<Map<String, dynamic>?>(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(arguments: "select"),
        builder: (_) => SelectTimeDoctorScreen(
          profile: widget.profile,
          specialty: specialty,
          selectedDate: selectedDate,
        ),
      ),
    );
    if (doctorTime == null) return;

    // Use robust keys (fallbacks) when building list item
    final item = {
      "specialty": specialty,
      "doctor": doctorTime["doctor"] ?? doctorTime["Doctor"] ?? doctorTime,
      "date": doctorTime["date"] ?? selectedDate,
      "time": doctorTime["time"] ?? doctorTime["timeRange"] ?? "",
      "scheduleId": doctorTime["scheduleId"] ??
          doctorTime["ScheduleID"] ??
          doctorTime["scheduleId"],
      "timeSlotId": doctorTime["timeSlotId"] ??
          doctorTime["TimeSlotID"] ??
          doctorTime["timeSlotID"] ??
          doctorTime["timeSlotId"],
      "dateString": doctorTime["dateString"] ??
          FormatUtils.toDateString(doctorTime["date"] ?? selectedDate),
    };

    setState(() {
      selectedSpecialties.add(Map<String, dynamic>.from(item));
    });
  }

  // =============================================================
  // EDIT item
  // =============================================================
  Future<void> _onEditSpecialty(int index) async {
    final item = selectedSpecialties[index];
    final specialty = item["specialty"];

    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: const [
          ListTile(
              leading: Icon(Icons.edit),
              title: Text("Sửa chuyên khoa"),
              contentPadding: EdgeInsets.symmetric(horizontal: 16),
              subtitle: Text("Thay đổi toàn bộ chuyên khoa + giờ khám")),
          Divider(height: 1),
        ]),
      ),
    );

    if (choice == null) return;

    if (choice == "edit_specialty") {
      final newSp = await Navigator.push<Map<String, dynamic>?>(
        context,
        MaterialPageRoute(
          settings: const RouteSettings(arguments: "select"),
          builder: (_) => SpecialtyListScreen(profile: widget.profile),
        ),
      );
      if (newSp == null) return;

      final newDate = await Navigator.push<DateTime?>(
        context,
        MaterialPageRoute(
          settings: const RouteSettings(arguments: "select"),
          builder: (_) =>
              SelectDateScreen(profile: widget.profile, specialty: newSp),
        ),
      );
      if (newDate == null) return;

      final newDoc = await Navigator.push<Map<String, dynamic>?>(
        context,
        MaterialPageRoute(
          settings: const RouteSettings(arguments: "select"),
          builder: (_) => SelectTimeDoctorScreen(
            profile: widget.profile,
            specialty: newSp,
            selectedDate: newDate,
          ),
        ),
      );
      if (newDoc == null) return;

      setState(() {
        selectedSpecialties[index] = {
          "specialty": newSp,
          "doctor": newDoc["doctor"],
          "date": newDoc["date"],
          "time": newDoc["time"],
          "scheduleId": newDoc["scheduleId"],
          "timeSlotId": newDoc["timeSlotId"],
          "dateString": newDoc["dateString"],
        };
      });
    }
  }

  // =============================================================
  // REMOVE item
  // =============================================================
  void _removeSpecialty(int index) {
    setState(() => selectedSpecialties.removeAt(index));
  }

  // =============================================================
  // PRICE
  // =============================================================
  int get totalPrice {
    int total = 0;
    for (var item in selectedSpecialties) {
      final sp = item["specialty"];
      final p = sp?["Price"] ?? sp?["price"] ?? sp?["Fee"] ?? 0;

      if (p is int) total += p;
      if (p is String) {
        total += int.tryParse(p.replaceAll(RegExp(r'\D'), '')) ?? 0;
      }
    }
    return total;
  }

  String _format(int price) => formatPrice(price);

  // =============================================================
  // PAYMENT
  // =============================================================
  void _goToPayment() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(
          totalAmount: totalPrice,
          profile: widget.profile,
          items: selectedSpecialties,
        ),
      ),
    );
  }

  // =============================================================
  // UI START
  // =============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F7FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        title: const Text(
          "Xác nhận thông tin khám",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: _stepProgress(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _profileTile(),
                  const SizedBox(height: 16),
                  _selectedList(),
                  const SizedBox(height: 20),
                  _totalPriceBox(),
                ],
              ),
            ),
          ),
          _bottomButtons(),
        ],
      ),
    );
  }

  // =============================================================
  // STEP PROGRESS UI
  // =============================================================
  Widget _stepProgress() {
    const steps = [
      Icons.person,
      Icons.medical_services_outlined,
      Icons.calendar_today,
      Icons.access_time,
      Icons.wallet,
    ];

    return Row(
      children: List.generate(steps.length, (i) {
        final active = i < 5;

        return Expanded(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color:
                  active ? primary.withOpacity(0.15) : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  steps[i],
                  color: active ? primary : Colors.grey,
                ),
              ),
              if (i < 4)
                Container(
                  height: 2,
                  width: 50,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  color: Colors.grey.shade300,
                ),
            ],
          ),
        );
      }),
    );
  }

  // =============================================================
  // PROFILE BOX
  // =============================================================
  Widget _profileTile() {
    final name = profileName(widget.profile);
    final phone = getStr(widget.profile, ["Phone", "phone"]);
    final gender = getStr(widget.profile, ["Gender", "gender"]);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.person, color: Colors.blue),
            const SizedBox(width: 10),
            Expanded(
                child: Text(name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16))),
          ]),
          const SizedBox(height: 6),
          Text("Giới tính: $gender"),
          Text("SĐT: $phone"),
        ],
      ),
    );
  }

  // safe get specialty name (try many keys)
  String _specialtyName(dynamic sp) {
    try {
      if (sp == null) return '-';
      if (sp is Map) {
        return (sp['DepartmentName'] ??
            sp['departmentName'] ??
            sp['name'] ??
            sp['Name'] ??
            sp['Department']?['name'] ??
            sp['department']?['name'] ??
            '-')
            .toString();
      }
      return sp.toString();
    } catch (_) {
      return '-';
    }
  }

  // =============================================================
  // SELECTED LIST
  // =============================================================
  Widget _selectedList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Chuyên khoa đã chọn (${selectedSpecialties.length})",
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 10),
        if (selectedSpecialties.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300)),
            child: const Text(
              "Bạn chưa chọn chuyên khoa. Nhấn 'Thêm chuyên khoa' để bắt đầu.",
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ...List.generate(selectedSpecialties.length, (i) {
          final item = selectedSpecialties[i];

          final specialtyName = _specialtyName(item["specialty"]);
          final date = item["date"];
          final dateStr = item["dateString"] ??
              (date is DateTime ? FormatUtils.toDateString(date) : date?.toString() ?? "-");
          final doctorName = item["doctor"]?["name"] ??
              item["doctor"]?["FullName"] ??
              item["doctor"]?["fullName"] ??
              "-";
          final room = item["doctor"]?["room"] ?? item["doctor"]?["Room"] ?? "";

          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                      child: Text(
                        specialtyName,
                        style:
                        TextStyle(color: primary, fontWeight: FontWeight.bold),
                      )),
                  IconButton(
                      onPressed: () => _onEditSpecialty(i),
                      icon: const Icon(Icons.edit, color: Colors.orange)),
                  IconButton(
                      onPressed: () => _removeSpecialty(i),
                      icon: const Icon(Icons.delete, color: Colors.red)),
                ]),
                Text("Ngày khám: ${formatDate(item["date"] ?? dateStr)}"),
                Text("Giờ khám: ${item["time"] ?? "-"}"),
                Text("Bác sĩ: $doctorName ${room.isNotEmpty ? '($room)' : ''}"),
              ],
            ),
          );
        })
      ],
    );
  }

  // =============================================================
  // TOTAL PRICE UI
  // =============================================================
  Widget _totalPriceBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("Tổng tiền khám:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          Text(
            _format(totalPrice),
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.green, fontSize: 18),
          ),
        ],
      ),
    );
  }

  // =============================================================
  // BOTTOM BUTTONS
  // =============================================================
  Widget _bottomButtons() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _addSpecialtyFlow,
              icon: const Icon(Icons.add),
              label: const Text("Thêm chuyên khoa"),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: primary),
                foregroundColor: primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: selectedSpecialties.isEmpty ? null : _goToPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text("Tiếp tục",
                  style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
